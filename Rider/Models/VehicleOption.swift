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
    let assetName: String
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
        VehicleOption(id: "bike",     name: "Bike",     assetName: "bike",     etaMinutes: 4, priceRupees: 45),
        VehicleOption(id: "rickshaw", name: "Rickshaw", assetName: "rickshaw", etaMinutes: 6, priceRupees: 65),
    ]

    // Maps an API vehicle type string to a display VehicleOption.
    static func from(apiType: String) -> VehicleOption {
        switch apiType {
        case "bike":      return VehicleOption(id: "bike",      name: "Bike",      assetName: "bike",     etaMinutes: 4, priceRupees: nil)
        case "scooter":   return VehicleOption(id: "scooter",   name: "Scooter",   assetName: "bike",     etaMinutes: 4, priceRupees: nil)
        case "auto":      return VehicleOption(id: "auto",      name: "Auto",      assetName: "rickshaw", etaMinutes: 5, priceRupees: nil)
        case "rickshaw":  return VehicleOption(id: "rickshaw",  name: "Rickshaw",  assetName: "rickshaw", etaMinutes: 6, priceRupees: nil)
        case "cab":       return VehicleOption(id: "cab",       name: "Cab",       assetName: "cab",      etaMinutes: 6, priceRupees: nil)
        case "sedan":     return VehicleOption(id: "sedan",     name: "Sedan",     assetName: "sedan",    etaMinutes: 8, priceRupees: nil)
        case "suv":       return VehicleOption(id: "suv",       name: "SUV",       assetName: "sedan",    etaMinutes: 8, priceRupees: nil)
        case "hatchback": return VehicleOption(id: "hatchback", name: "Hatchback", assetName: "cab",      etaMinutes: 7, priceRupees: nil)
        case "car":       return VehicleOption(id: "car",       name: "Car",       assetName: "cab",      etaMinutes: 6, priceRupees: nil)
        default:          return VehicleOption(id: apiType, name: apiType.capitalized, assetName: "",     etaMinutes: 5, priceRupees: nil)
        }
    }
}

// MARK: - API models (/vehicles/services/list)

struct ServiceItem: Decodable {
    let serviceId: String
    let vehicleType: String
    let displayName: String
    let description: String?
    let iconUrl: String?
    let sortOrder: Int
    let activeDrivers: Int

    enum CodingKeys: String, CodingKey {
        case serviceId     = "service_id"
        case vehicleType   = "vehicle_type"
        case displayName   = "display_name"
        case description
        case iconUrl       = "icon_url"
        case sortOrder     = "sort_order"
        case activeDrivers = "active_drivers"
    }
}

struct ServicesListResponse: Decodable {
    let total: Int
    let services: [ServiceItem]
}

extension VehicleOption {
    static func from(service: ServiceItem) -> VehicleOption {
        let base = VehicleOption.from(apiType: service.vehicleType)
        return VehicleOption(
            id:          service.vehicleType,
            name:        service.displayName,
            assetName:   base.assetName,
            etaMinutes:  base.etaMinutes,
            priceRupees: nil
        )
    }
}
