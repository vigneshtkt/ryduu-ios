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

    let locationManager = LocationManager()
    private var cancellables = Set<AnyCancellable>()

    func onAppear() {
        locationManager.requestPermission()
        let status = locationManager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.start()
        }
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

        await fetchFares(pickup: origin, drop: destination.placemark.coordinate)
    }

    func clearRoute() {
        route = nil
        destinationItem = nil
        fareEstimates = [:]
        isFollowingUser = true
    }

    // MARK: - Private

    private func fetchFares(pickup: CLLocationCoordinate2D, drop: CLLocationCoordinate2D) async {
        isFetchingFares = true
        defer { isFetchingFares = false }

        await withTaskGroup(of: (String, FareBreakdown?).self) { group in
            for vehicle in VehicleOption.all {
                group.addTask {
                    let fare = try? await TripDataProvider.shared.fetchFare(
                        vehicleType: vehicle.id,
                        pickup: pickup,
                        drop: drop
                    )
                    return (vehicle.id, fare)
                }
            }
            for await (vehicleId, fare) in group {
                if let fare { fareEstimates[vehicleId] = fare }
            }
        }
    }
}
