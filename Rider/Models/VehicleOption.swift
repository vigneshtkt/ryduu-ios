// Models/VehicleOption.swift
// Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// MODEL — VehicleOption
//
// PURPOSE
//   Represents a selectable vehicle category on the Vehicle Selection screen.
//   Conforms to Identifiable using an explicit String id (not UUID) for
//   stable ForEach rendering.
//
// USED BY
//   VehicleSelectionViewModel / VehicleSelectionView  (Screen 8)
//
// FIELDS
//   id:           String   — stable identifier: "bike" | "car" | "cab" | "sedan"
//   name:         String   — display label
//   icon:         String   — SF Symbol name
//   etaMinutes:   Int      — pickup ETA in minutes
//   priceRupees:  Int?     — flat price in INR; nil for metered (Bike)
//
// COMPUTED
//   formattedPrice  — "₹{n}" or "" when priceRupees is nil
//   formattedETA    — "{n} Mins"
//
// ALL VEHICLES  (VehicleOption.all)
//   id:"bike"   Bike   icon:bicycle         ETA:4 min  price:nil (metered)
//   id:"car"    Car    icon:car.fill         ETA:4 min  price:₹89
//   id:"cab"    CAB    icon:car.2.fill        ETA:6 min  price:₹120
//   id:"sedan"  Sedan  icon:car.side.fill    ETA:8 min  price:₹150
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

struct VehicleOption: Identifiable {
    let id: String
    let name: String
    let icon: String
    let etaMinutes: Int
    let priceRupees: Int?

    var formattedPrice: String {
        guard let price = priceRupees else { return "" }
        return "₹\(price)"
    }
    var formattedETA: String { return "\(etaMinutes) Mins" }
}

extension VehicleOption {
    static let all: [VehicleOption] = [
        VehicleOption(id: "bike",  name: "Bike",  icon: "bicycle",       etaMinutes: 4, priceRupees: nil),
        VehicleOption(id: "car",   name: "Car",   icon: "car.fill",      etaMinutes: 4, priceRupees: 89),
        VehicleOption(id: "cab",   name: "CAB",   icon: "car.2.fill",    etaMinutes: 6, priceRupees: 120),
        VehicleOption(id: "sedan", name: "Sedan", icon: "car.side.fill", etaMinutes: 8, priceRupees: 150),
    ]
}
