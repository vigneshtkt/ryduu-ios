import Foundation
import CoreLocation

@MainActor
final class TripDataProvider {
    static let shared = TripDataProvider()

    func fetchFare(
        vehicleType: String,
        pickup: CLLocationCoordinate2D,
        drop: CLLocationCoordinate2D
    ) async throws -> FareBreakdown? {
        let distanceKm = distanceBetween(pickup, drop)

        if AppConfig.useLocalData {
            return FareBreakdown.local(for: vehicleType)?.withDistance(distanceKm)
        }

        let response = try await TripEstimateService.shared.estimate(
            vehicleType: vehicleType,
            pickup: LocationPoint(lat: pickup.latitude, lng: pickup.longitude, address: nil),
            drop:   LocationPoint(lat: drop.latitude,   lng: drop.longitude,   address: nil)
        )

        return FareBreakdown(
            vehicleId:     response.vehicleType,
            estimatedFare: response.estimatedFare,
            distanceKm:    distanceKm,
            etaMins:       response.etaMins
        )
    }

    func bookTrip(
        pickup: LocationPoint,
        drop: LocationPoint,
        vehicleID: String,
        tip: Double = 0
    ) async throws -> TripResponse {
        if AppConfig.useLocalData {
            return TripResponse.localMock
        }
        let requestBody = TripBookRequest(pickup: pickup, drop: drop, vehicleId: vehicleID, tip: tip)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let body = try encoder.encode(requestBody)
        let payloadString = String(data: body, encoding: .utf8) ?? "<unreadable>"
        return try await APIClient.shared.request(API.Trips.book, method: "POST", body: body)
    }

    func fetchVehicleTypes() async throws -> [VehicleOption] {
        if AppConfig.useLocalData {
            return VehicleOption.all
        }
        let response: ServicesListResponse = try await APIClient.shared.request(API.Trips.vehiclesList)
        let sorted = response.services.sorted { $0.sortOrder < $1.sortOrder }
        return sorted.isEmpty ? VehicleOption.all : sorted.map { VehicleOption.from(service: $0) }
    }

    func fetchNearbyDrivers(
        lat: Double,
        lng: Double,
        radiusKm: Double = 5
    ) async throws -> [NearbyDriverInfo] {
        var components = URLComponents(string: API.Trips.driversNearby)!
        components.queryItems = [
            URLQueryItem(name: "lat",       value: "\(lat)"),
            URLQueryItem(name: "lng",       value: "\(lng)"),
            URLQueryItem(name: "radius_km", value: "\(radiusKm)")
        ]
        guard let url = components.url else {
            throw APIError.httpError(0, "Invalid URL")
        }
        let response: NearbyDriversResponse = try await APIClient.shared.request(url.absoluteString)
        return response.drivers
    }

    // MARK: - Private

    private func distanceBetween(
        _ a: CLLocationCoordinate2D,
        _ b: CLLocationCoordinate2D
    ) -> Double {
        let locA = CLLocation(latitude: a.latitude, longitude: a.longitude)
        let locB = CLLocation(latitude: b.latitude, longitude: b.longitude)
        return locA.distance(from: locB) / 1000  // metres → km
    }
}
