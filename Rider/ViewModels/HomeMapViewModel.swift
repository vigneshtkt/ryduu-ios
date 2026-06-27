import Foundation
import CoreLocation
import Combine

@MainActor
final class HomeMapViewModel: ObservableObject {

    @Published var isFollowingUser: Bool = true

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
        locationManager.location?.coordinate
    }
}
