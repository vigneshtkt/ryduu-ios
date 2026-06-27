//
//  RyduuTabBar.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// ROLE
//   Persistent bottom navigation bar embedded at the bottom of every
//   post-login screen (inside a VStack with the screen's main content).
//
// TABS
//   Ride    (icon: square.grid.2x2.fill)  → navigates to .locationSearch
//   Wallet  (icon: wallet.pass.fill)      → navigates to .wallet
//   Profile (icon: person.fill)           → TODO v1.1
//
// ACTIVE STATE DETECTION
//   "Ride" tab is highlighted when router.screen is any of:
//     .locationSearch, .vehicleSelection, .driverFound, .rideInProgress
//   "Wallet" tab is highlighted when router.screen == .wallet
//
// SCREENS THAT EMBED RyduuTabBar
//   LocationSearchView, VehicleSelectionView, RideInProgressView,
//   TripCompletedView, RateDriverView, WalletView
//
// USAGE
//   Embed as the last item in a VStack(spacing: 0) wrapping the full layout:
//     VStack(spacing: 0) {
//         screenContent
//         RyduuTabBar()
//     }
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct RyduuTabBar: View {
    @EnvironmentObject var router: AppRouter

    private var activeRideScreens: [AppScreen] {
        return [.locationSearch, .vehicleSelection, .driverFound, .rideInProgress]
    }

    var body: some View {
        HStack(spacing: 0) {
            RyduuTabItem(icon: "square.grid.2x2.fill", label: "Ride",
                         isSelected: activeRideScreens.contains(router.screen)) {
                router.navigate(to: .locationSearch)
            }
            RyduuTabItem(icon: "wallet.pass.fill", label: "Wallet",
                         isSelected: router.screen == .wallet) {
                router.navigate(to: .wallet)
            }
            RyduuTabItem(icon: "person.fill", label: "Profile",
                         isSelected: router.screen == .profile) {
                router.navigate(to: .profile)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 24)
        .background(
            Color.white
                .shadow(color: .black.opacity(0.08), radius: 8, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

private struct RyduuTabItem: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? Color.Ryduu.green : Color.Ryduu.gray2)
                Text(label)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.Ryduu.green : Color.Ryduu.gray2)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
