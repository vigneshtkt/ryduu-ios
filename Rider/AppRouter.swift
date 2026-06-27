//
//  AppRouter.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// ROLE
//   Central navigation state machine for the entire app.
//   Owns the single source of truth — `screen: AppScreen` — injected once via
//   `.environmentObject(router)` in ContentView, read by every child via
//   `@EnvironmentObject var router: AppRouter`.
//
// COMPLETE SCREEN FLOW  (v1.0 — linear)
//
//   [1] Splash          — 2.5 s auto-advance                   → Login
//   [2] Login           — "Continue With Mobile" / "Login OTP" → OTPView
//   [3] OTPView         — 4-digit code entry, Verify           → OTPSuccessView
//   [4] OTPSuccessView  — animated checkmark, Continue         → LocationSearch
//   [5] LocationSearch  — destination search / recent places   → DriverFound
//   [6] DriverFound     — matched driver card + 3-min timer    → RideInProgress
//   [7] RideInProgress  — live map + animated car + ETA        → VehicleSelection
//   [8] VehicleSelection— pick Bike/Car/CAB/Sedan, fare view   → TripCompleted
//   [9] TripCompleted   — fare summary + pay (Cash/UPI/Wallet) → RateDriver
//  [10] RateDriver      — 1-5 stars + tags + feedback box      → Wallet
//  [11] Wallet          — balance, quick-add, tx history       (tab bar hub)
//
// TAB BAR SCREENS  (RyduuTabBar embedded)
//   Ride    → .locationSearch
//   Wallet  → .wallet
//   Profile → TODO v1.1
//
// NAVIGATION RULE
//   VMs must NOT store AppRouter. Pass as parameter to action funcs:
//     func confirm(router: AppRouter) { router.navigate(to: .nextScreen) }
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI
import Combine

enum AppScreen {
    case splash, login, otp, otpSuccess
    case locationSearch
    case vehicleSelection, driverFound, rideInProgress
    case tripCompleted, rateDriver, wallet, profile, rideHistory
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var screen: AppScreen = .splash
    var pendingPhone: String = ""
    var pendingOTP: String = ""

    func navigate(to screen: AppScreen) {
        withAnimation(.easeInOut(duration: 0.35)) {
            self.screen = screen
        }
    }
}
