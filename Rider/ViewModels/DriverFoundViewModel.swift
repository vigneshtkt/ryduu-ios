//
//  DriverFoundViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  DriverFoundView  (Screen [6 / 11])
//
// STATE
//   remainingSeconds: Int   — countdown from 180 (3 min), decrements every second
//
// DATA (mock)
//   driver              — Driver.sample (Raju Kumar, 4.8★, KA 05 AB 1234)
//   driverBadgeName     — "Popun"
//   totalRides          — 245
//   vehicleDescription  — "Yellow Electric Scooter"
//   arrivalInfo         — "Arriving In 3min - 2.1 Km Away"
//   starRating          — 4.2
//
// COMPUTED
//   formattedTime  — "MM:SS" string from remainingSeconds
//
// ACTIONS
//   startCountdown(router:)  — launches async Task; decrements every second;
//                              navigates to .rideInProgress when time reaches 0
//   cancelCountdown()        — cancels the async Task (call in .onDisappear)
//   proceedToRide(router:)   — cancels countdown, navigates to .rideInProgress
//   cancelRide(router:)      — cancels countdown, navigates to .locationSearch
//
// CONCURRENCY NOTE
//   Uses Swift structured concurrency (Task + Task.sleep).
//   countdownTask must be cancelled on view disappear to prevent memory leaks.
//
// FLOW TRANSITIONS
//   startCountdown / proceedToRide  →  .rideInProgress
//   cancelRide                      →  .locationSearch
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

@MainActor
final class DriverFoundViewModel: ObservableObject {
    @Published var remainingSeconds: Int = 180

    let driver: Driver = .sample
    let driverBadgeName: String = "Popun"
    let totalRides: Int = 245
    let vehicleDescription: String = "Yellow Electric Scooter"
    let arrivalInfo: String = "Arriving In 3min - 2.1 Km Away"
    let starRating: Double = 4.2

    private var countdownTask: Task<Void, Never>?

    var formattedTime: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    func startCountdown(router: AppRouter) {
        countdownTask = Task {
            while !Task.isCancelled && self.remainingSeconds > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self.remainingSeconds -= 1
            }
            guard !Task.isCancelled else { return }
            router.navigate(to: .rideInProgress)
        }
    }

    func cancelCountdown() {
        countdownTask?.cancel()
    }

    func proceedToRide(router: AppRouter) {
        cancelCountdown()
        router.navigate(to: .rideInProgress)
    }

    func cancelRide(router: AppRouter) {
        cancelCountdown()
        router.navigate(to: .locationSearch)
    }
}
