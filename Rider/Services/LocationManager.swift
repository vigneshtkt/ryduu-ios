import Foundation
import CoreLocation
import Combine

@MainActor
final class LocationManager: NSObject, ObservableObject {

    @Published private(set) var location: CLLocation?
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var isLocating: Bool = false

    let locationPublisher = PassthroughSubject<CLLocation, Never>()

    private let clManager: CLLocationManager

    override init() {
        clManager = CLLocationManager()
        super.init()
        clManager.delegate        = self
        clManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        clManager.distanceFilter  = 5
        clManager.activityType    = .automotiveNavigation
        authorizationStatus       = clManager.authorizationStatus
    }

    func requestPermission() {
        clManager.requestWhenInUseAuthorization()
    }

    func start() {
        guard !isLocating else { return }
        isLocating = true
        clManager.startUpdatingLocation()
    }

    func stop() {
        isLocating = false
        clManager.stopUpdatingLocation()
    }
}

extension LocationManager: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                self.start()
            }
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let loc = locations.last,
              loc.horizontalAccuracy > 0,
              loc.horizontalAccuracy < 100,
              loc.timestamp.timeIntervalSinceNow > -30 else { return }
        Task { @MainActor in
            self.location = loc
            self.locationPublisher.send(loc)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("[LocationManager] \(error.localizedDescription)")
    }
}
