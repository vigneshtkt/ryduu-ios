import Foundation
import CoreLocation
import MapKit
import Combine

@MainActor
final class HomeMapViewModel: ObservableObject {

    @Published var isFollowingUser: Bool = true
    @Published var route: MKRoute?
    @Published var destinationItem: MKMapItem?
    @Published var fareEstimates: [String: FareBreakdown] = [:]
    @Published var isFetchingFares: Bool = false
    @Published var nearbyDrivers: [NearbyDriverInfo] = []
    @Published var isBooking: Bool = false
    @Published var bookingError: String?
    @Published var vehicleOptions: [VehicleOption] = VehicleOption.all

    let locationManager = LocationManager()
    private var cancellables = Set<AnyCancellable>()
    private var nearbyDriversTimer: AnyCancellable?

    func onAppear() {
        locationManager.requestPermission()
        let status = locationManager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.start()
        }
        Task { await refreshNearbyDrivers() }
        Task { await loadVehicleOptions() }
        startNearbyDriversPolling()
    }

    func recenter() {
        isFollowingUser = true
    }

    var currentCoordinate: CLLocationCoordinate2D? {
        return locationManager.location?.coordinate
    }

    func calculateRoute(to destination: MKMapItem, from origin: CLLocationCoordinate2D) async {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: origin))
        request.destination = destination
        request.transportType = .automobile

        let directions = MKDirections(request: request)
        guard let response = try? await directions.calculate(),
              let firstRoute = response.routes.first else { return }

        self.route = firstRoute
        self.destinationItem = destination
        self.isFollowingUser = false
    }

    func clearRoute() {
        route = nil
        destinationItem = nil
        fareEstimates = [:]
        isFollowingUser = true
        bookingError = nil
    }

    func bookTrip(vehicleID: String, router: AppRouter) async {
        guard let origin = currentCoordinate,
              let destination = destinationItem else {
            bookTripLog([
                "reason":          "missing_context",
                "has_origin":      currentCoordinate != nil,
                "has_destination": destinationItem != nil
            ])
            return
        }

        let dropCoord = destination.placemark.coordinate
        let pickup: [String: Any] = ["lat": origin.latitude,    "lng": origin.longitude]
        let drop:   [String: Any] = ["lat": dropCoord.latitude, "lng": dropCoord.longitude,
                                     "address": destination.name ?? ""]
        bookTripLog(["vehicle_id": vehicleID, "pickup": pickup, "drop": drop])

        isBooking = true
        bookingError = nil
        defer { isBooking = false }

        do {
            let response = try await TripDataProvider.shared.bookTrip(
                pickup: LocationPoint(lat: origin.latitude, lng: origin.longitude, address: nil),
                drop: LocationPoint(lat: dropCoord.latitude, lng: dropCoord.longitude,
                                    address: destination.name),
                vehicleID: vehicleID
            )
            var resp: [String: Any] = [
                "trip_id":  response.tripId,
                "status":   response.status,
                "rider_id": response.riderId,
                "fare":     response.fare ?? 0
            ]
            if let d = response.driverId  { resp["driver_id"]  = d }
            if let v = response.vehicleId { resp["vehicle_id"] = v }
            bookTripLog(resp)
            router.navigate(to: .driverFound)
        } catch {
            bookTripLog(["message": error.localizedDescription, "raw": "\(error)"])
            bookingError = error.localizedDescription
        }
    }

    private func bookTripLog(_ payload: [String: Any]) {
        let wrapper: [String: Any] = ["data": payload]
        guard let data = try? JSONSerialization.data(withJSONObject: wrapper, options: .prettyPrinted),
              let json = String(data: data, encoding: .utf8) else { return }
        print(json)
    }

    // MARK: - Vehicle Options

    private func loadVehicleOptions() async {
        do {
            let options = try await TripDataProvider.shared.fetchVehicleTypes()
            vehicleOptions = options
        } catch { }
    }

    // MARK: - Nearby Drivers

    private func startNearbyDriversPolling() {
        guard nearbyDriversTimer == nil else { return }
        nearbyDriversTimer = Timer.publish(every: 15, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                Task { await self?.refreshNearbyDrivers() }
            }
    }

    private func refreshNearbyDrivers() async {
        if AppConfig.useLocalData {
            nearbyDrivers = NearbyDriverInfo.localMock
            return
        }
        guard let coord = currentCoordinate else { return }
        do {
            nearbyDrivers = try await TripDataProvider.shared.fetchNearbyDrivers(
                lat: coord.latitude,
                lng: coord.longitude
            )
        } catch { }
    }

    // MARK: - Fare

    func fetchFareForVehicle(_ vehicleID: String) async {
        guard let origin = currentCoordinate,
              let destination = destinationItem else { return }
        guard fareEstimates[vehicleID] == nil else { return }  // already cached

        isFetchingFares = true
        defer { isFetchingFares = false }

        let fare = try? await TripDataProvider.shared.fetchFare(
            vehicleType: vehicleID,
            pickup: origin,
            drop: destination.placemark.coordinate
        )
        if let fare { fareEstimates[vehicleID] = fare }
    }
}
