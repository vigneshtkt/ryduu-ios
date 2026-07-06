//
//  ContentView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// ROLE
//   Root view of the app. Instantiates AppRouter (@StateObject) and injects it
//   as an environment object so every descendant can access it.
//
// RESPONSIBILITIES
//   1. Switch on router.screen to render the correct full-screen view.
//   2. Own the 2.5-second splash auto-advance Task (navigates .splash → .login).
//
// SCREEN SWITCH MAP
//   .splash           → SplashView
//   .login            → LoginView
//   .otp              → OTPView
//   .otpSuccess       → OTPSuccessView
//   .locationSearch   → LocationSearchView   ← first post-auth screen
//   .vehicleSelection → VehicleSelectionView
//   .driverFound      → DriverFoundView
//   .rideInProgress   → RideInProgressView
//   .tripCompleted    → TripCompletedView
//   .rateDriver       → RateDriverView
//   .wallet           → WalletView
//
// ANIMATION
//   All transitions use AppRouter.navigate(to:) which wraps in
//   .easeInOut(duration: 0.35) — no NavigationStack or sheet state used.
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct ContentView: View {
    @StateObject private var router = AppRouter()
    @EnvironmentObject private var session: UserSession

    var body: some View {
        ZStack {
            switch router.screen {
            case .splash:           SplashView()
            case .login:            LoginView()
            case .otp:              OTPView(otpCode: router.pendingOTP)
            case .otpSuccess:       OTPSuccessView()
            case .locationSearch:   LocationSearchView()
            case .vehicleSelection: VehicleSelectionView()
            case .driverFound:      DriverFoundView()
            case .rideInProgress:   RideInProgressView()
            case .tripCompleted:    TripCompletedView()
            case .rateDriver:       RateDriverView()
            case .wallet:           WalletView()
            case .profile:          ProfileView()
            case .rideHistory:      RideHistoryView()
            }
        }
        .environmentObject(router)
        .task {
            try? await Task.sleep(for: .seconds(2.5))
            guard router.screen == .splash else { return }
            if session.isLoggedIn {
                router.navigate(to: .locationSearch)
                Task { await session.load() }
            } else {
                router.navigate(to: .login)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .sessionExpired)) { _ in
            session.logout()
            router.navigate(to: .login)
        }
    }
}

#Preview {
    ContentView()
}
