//
//  TripCompletedViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  TripCompletedView  (Screen [9 / 11])
//
// STATE
//   selectedPayment: PaymentOption  — active payment tab (.wallet by default)
//
// PAYMENT OPTIONS  (PaymentOption enum)
//   .cash    — "Cash"
//   .upi     — "UPI"
//   .wallet  — "Wallet"  ← default
//
// DATA (mock)
//   driverName:      "Rajesh Kumar"
//   distanceKm:      12.5
//   durationMinutes: 28
//   pickupTime:      "10:15 AM"
//   dropoffTime:     "10:43 AM"
//   baseFare:        ₹100
//   distanceFare:    ₹25
//   tip:             ₹25
//   walletBalance:   ₹145
//
// COMPUTED
//   totalFare         — baseFare + distanceFare + tip  = ₹150
//   formattedTotal    — "₹150"
//   formattedDistance — "12.5 Km"
//   formattedDuration — "28 Mins"
//
// ACTIONS
//   pay(router:)        — router.navigate(to: .rateDriver)
//   rateDriver(router:) — router.navigate(to: .rateDriver)
//
// FLOW TRANSITIONS
//   pay / rateDriver  →  .rateDriver
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

enum PaymentOption: String, CaseIterable {
    case cash = "Cash"
    case upi  = "UPI"
    case wallet = "Wallet"
}

@MainActor
final class TripCompletedViewModel: ObservableObject {
    @Published var selectedPayment: PaymentOption = .wallet

    let driverName: String = "Rajesh Kumar"
    let distanceKm: Double = 12.5
    let durationMinutes: Int = 28
    let pickupTime: String = "10:15 AM"
    let dropoffTime: String = "10:43 AM"
    let baseFare: Int = 100
    let distanceFare: Int = 25
    let tip: Int = 25
    let walletBalance: Int = 145

    var totalFare: Int { return baseFare + distanceFare + tip }
    var formattedTotal: String { return "₹\(totalFare)" }
    var formattedDistance: String { return String(format: "%.1f Km", distanceKm) }
    var formattedDuration: String { return "\(durationMinutes) Mins" }

    func pay(router: AppRouter) {
        router.navigate(to: .rateDriver)
    }

    func rateDriver(router: AppRouter) {
        router.navigate(to: .rateDriver)
    }
}
