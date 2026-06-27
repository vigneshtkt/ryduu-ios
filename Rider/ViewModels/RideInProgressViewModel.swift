//
//  RideInProgressViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  RideInProgressView  (Screen [7 / 11])
//
// STATE
//   driverOffset: CGFloat  — animates the car icon on the map (-20 ↔ 0 oscillation)
//
// DATA (mock)
//   driver              — Driver.sample (Raju Kumar, 4.8★, TN 01 AB 1234)
//   vehicleDescription  — "Yellow Scooter - TN 01 AB 1234"
//   distanceAway        — "2.1km Away - Arriving In 3mins"
//   etaMinutes          — "40 min"
//
// ACTIONS
//   startAnimation()     — triggers infinite easeInOut oscillation on driverOffset
//                          called in .onAppear of RideInProgressView
//   endRide(router:)     — router.navigate(to: .vehicleSelection)
//
// ANIMATION NOTE
//   withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true))
//   Applied to driverOffset — moves the car SF Symbol on the map background.
//
// FLOW TRANSITIONS
//   endRide  →  .vehicleSelection
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

@MainActor
final class RideInProgressViewModel: ObservableObject {
    @Published var driverOffset: CGFloat = 0

    let driver: Driver = .sample
    let vehicleDescription: String = "Yellow Scooter - TN 01 AB 1234"
    let distanceAway: String = "2.1km Away - Arriving In 3mins"
    let etaMinutes: String = "40 min"

    func startAnimation() {
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            driverOffset = -20
        }
    }

    func endRide(router: AppRouter) {
        router.navigate(to: .vehicleSelection)
    }
}
