//
//  LocationSearchViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  LocationSearchView  (Screen [5 / 11])
//
// STATE
//   searchText: String     — bound to the destination search TextField
//
// DATA (mock / stub)
//   currentLocation        — "My Location - Tirunelveli"
//   suggestedPlaces        — 3 × SuggestedPlace items (id, title, subtitle)
//   recentLocations        — [(iconName, label)] for Home and Work chips
//
// ACTIONS
//   selectPlace(_:router:)          — user taps a suggested place
//                                     → router.navigate(to: .driverFound)
//   selectCurrentLocation(router:)  — user taps the current location card
//                                     → router.navigate(to: .driverFound)
//
// FUTURE
//   searchText should drive live place search via Maps / Places API.
//   suggestedPlaces and recentLocations should be server-backed.
//
// FLOW TRANSITIONS
//   selectPlace / selectCurrentLocation  →  .driverFound
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

struct SuggestedPlace: Identifiable {
    let id: String
    let title: String
    let subtitle: String
}

@MainActor
final class LocationSearchViewModel: ObservableObject {
    @Published var searchText: String = ""

    let currentLocation: String = "My Location - Tirunelveli"

    let suggestedPlaces: [SuggestedPlace] = [
        SuggestedPlace(id: "p1", title: "Tamil Nadu, New Delhi, Delhi India", subtitle: "Delhi, New Delhi"),
        SuggestedPlace(id: "p2", title: "Tamil Nadu, New Delhi, Delhi India", subtitle: "Delhi, New Delhi"),
        SuggestedPlace(id: "p3", title: "Tamil Nadu, New Delhi, Delhi India", subtitle: "Delhi, New Delhi"),
    ]

    let recentLocations: [(String, String)] = [
        ("house.fill",  "Home"),
        ("briefcase.fill", "Work"),
    ]

    func selectPlace(_ place: SuggestedPlace, router: AppRouter) {
        router.navigate(to: .driverFound)
    }

    func selectCurrentLocation(router: AppRouter) {
        router.navigate(to: .driverFound)
    }
}
