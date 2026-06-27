//
//  VehicleSelectionViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  VehicleSelectionView  (Screen [8 / 11])
//
// STATE
//   selectedVehicleID: String  — currently selected vehicle ("car" by default)
//
// DATA (mock)
//   vehicles        — VehicleOption.all  (Bike, Car, CAB, Sedan)
//   destination     — "Tirunelveli"
//   trafficETA      — "9 min"
//   trafficLabel    — "Heavy traffic"
//   baseFare        — ₹65
//   distanceFare    — ₹24
//   distanceKm      — 8.2 km
//   waitingFare     — ₹80
//
// COMPUTED
//   selectedVehicle       — first vehicle matching selectedVehicleID
//   confirmButtonTitle    — "Confirm Ride - ₹{price}" or "Confirm Ride" for Bike
//
// ACTIONS
//   select(_:)             — updates selectedVehicleID
//   confirmRide(router:)   — router.navigate(to: .tripCompleted)
//
// FLOW TRANSITIONS
//   confirmRide  →  .tripCompleted
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

@MainActor
final class VehicleSelectionViewModel: ObservableObject {
    @Published var selectedVehicleID: String = "bike"

    let vehicles: [VehicleOption] = VehicleOption.all
    let destination: String = "Tirunelveli"
    let trafficETA: String = "9 min"
    let trafficLabel: String = "Heavy traffic"

    var selectedVehicle: VehicleOption? {
        vehicles.first { $0.id == selectedVehicleID }
    }

    var currentFare: FareBreakdown? {
        FareBreakdown.local(for: selectedVehicleID)
    }

    var confirmButtonTitle: String {
        guard let price = selectedVehicle?.priceRupees else { return "Confirm Ride" }
        return "Confirm Ride - ₹\(price)"
    }

    func select(_ vehicle: VehicleOption) {
        selectedVehicleID = vehicle.id
    }

    func confirmRide(router: AppRouter) {
        router.navigate(to: .tripCompleted)
    }
}
