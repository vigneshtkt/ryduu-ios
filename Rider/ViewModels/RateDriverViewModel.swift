//
//  RateDriverViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  RateDriverView  (Screen [10 / 11])
//
// STATE
//   rating: Int              — selected star count (1–5, default 5)
//   selectedTags: Set<String>— active feedback tag chips (default: {"Safe Driving"})
//   feedback: String         — free-text input bound to TextEditor
//
// DATA (mock)
//   driverName:         "Rajesh Kumar"
//   vehicleName:        "Yellow"
//   vehicleDescription: "Electric Scooter - TN 01 AB 1234"
//   feedbackTags:       ["Safe Driving","Friendly","On Time","Clean","Professional"]
//
// ACTIONS
//   toggleTag(_:)            — adds or removes a tag from selectedTags
//   submitRating(router:)    — (stub) submits rating → router.navigate(to: .wallet)
//                              Production: POST rating to backend before navigating
//   skip(router:)            — router.navigate(to: .wallet)
//
// FLOW TRANSITIONS
//   submitRating / skip  →  .wallet
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

@MainActor
final class RateDriverViewModel: ObservableObject {
    @Published var rating: Int = 5
    @Published var selectedTags: Set<String> = ["Safe Driving"]
    @Published var feedback: String = ""

    let driverName: String = "Rajesh Kumar"
    let vehicleName: String = "Yellow"
    let vehicleDescription: String = "Electric Scooter - TN 01 AB 1234"

    let feedbackTags: [String] = ["Safe Driving", "Friendly", "On Time", "Clean", "Professional"]

    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }

    func submitRating(router: AppRouter) {
        router.navigate(to: .wallet)
    }

    func skip(router: AppRouter) {
        router.navigate(to: .wallet)
    }
}
