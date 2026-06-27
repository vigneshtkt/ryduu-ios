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
