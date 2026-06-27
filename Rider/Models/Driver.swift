// Models/Driver.swift
// Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// MODEL — Driver
//
// USED BY
//   DriverFoundViewModel  (Screen 6)  — driver card, badge, arrival info
//   RideInProgressViewModel (Screen 7) — driver strip, bottom panel
//
// FIELDS
//   name:          String  — driver's full display name
//   rating:        Double  — average rating 0.0–5.0
//   vehiclePlate:  String  — vehicle registration number
//   etaMinutes:    Int     — current pickup ETA in minutes
//
// COMPUTED
//   formattedRating  — String, 1 decimal place (e.g. "4.8")
//   etaDescription   — "{n} min away"
//   ratingAndPlate   — "{rating}  •  {plate}" — used in driver cards
//
// SAMPLE
//   Driver.sample — Raju Kumar, 4.8★, KA 05 AB 1234, 2 min away
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

struct Driver {
    let name: String
    let rating: Double
    let vehiclePlate: String
    let etaMinutes: Int

    var formattedRating: String { return String(format: "%.1f", rating) }
    var etaDescription: String { return "\(etaMinutes) min away" }
    var ratingAndPlate: String { return "\(formattedRating)  •  \(vehiclePlate)" }
}

extension Driver {
    static let sample = Driver(
        name: "Raju Kumar",
        rating: 4.8,
        vehiclePlate: "KA 05 AB 1234",
        etaMinutes: 2
    )
}
