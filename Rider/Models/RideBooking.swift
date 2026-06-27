// Models/RideBooking.swift
// Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// MODEL — RideBooking
//
// PURPOSE
//   Encapsulates all data for a single ride booking — pickup/drop locations,
//   distance, duration, and fare breakdown.
//
// USED BY
//   TripCompletedViewModel (Screen 9) — fare summary, total display
//   (future) RideInProgressViewModel — may surface booking context
//
// FIELDS
//   from:            String  — pickup location label
//   to:              String  — drop-off location label
//   distanceKm:      Double  — trip distance in kilometres
//   durationMinutes: Int     — estimated trip duration
//   baseFare:        Int     — fixed starting fare in INR
//   distanceFare:    Int     — per-km fare component in INR
//   platformFee:     Int     — Ryduu service/platform charge in INR
//
// COMPUTED
//   totalFare         — baseFare + distanceFare + platformFee
//   formattedDistance — "{n.n} km"
//   formattedDuration — "{n} min"
//   formattedTotal    — "₹{total}"
//
// SAMPLE
//   from: "Your Location", to: "Office - MG Road, Bangalore"
//   5.2 km, 18 min, base ₹30 + distance ₹52 + platform ₹5 = ₹87
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

struct RideBooking {
    let from: String
    let to: String
    let distanceKm: Double
    let durationMinutes: Int
    let baseFare: Int
    let distanceFare: Int
    let platformFee: Int

    var totalFare: Int { return baseFare + distanceFare + platformFee }
    var formattedDistance: String { return String(format: "%.1f km", distanceKm) }
    var formattedDuration: String { return "\(durationMinutes) min" }
    var formattedTotal: String { return "₹\(totalFare)" }
}

extension RideBooking {
    static let sample = RideBooking(
        from: "Your Location",
        to: "Office - MG Road, Bangalore",
        distanceKm: 5.2,
        durationMinutes: 18,
        baseFare: 30,
        distanceFare: 52,
        platformFee: 5
    )
}
