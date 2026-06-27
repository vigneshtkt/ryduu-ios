// Models/PaymentMethod.swift
// Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// MODEL — PaymentMethod
//
// PURPOSE
//   Represents a payment option available at the Trip Completed screen.
//   Conforms to Identifiable using explicit String id for stable rendering.
//   Note: In TripCompletedView the segmented tabs use PaymentOption enum —
//   this model is reserved for future list-style payment selection (e.g. card
//   management screen or a full payment sheet).
//
// USED BY
//   (Future) Payment sheet / saved cards screen
//
// FIELDS
//   id:       String  — stable identifier: "upi" | "card" | "cash"
//   name:     String  — display label
//   icon:     String  — SF Symbol name
//   subtitle: String  — short description shown below the name
//
// ALL PAYMENT METHODS  (PaymentMethod.all)
//   id:"upi"   UPI    icon:indianrupeesign.circle.fill  subtitle:"Pay via UPI apps"
//   id:"card"  Card   icon:creditcard.fill              subtitle:"Credit / Debit Card"
//   id:"cash"  Cash   icon:banknote.fill                subtitle:"Pay the driver directly"
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

struct PaymentMethod: Identifiable {
    let id: String
    let name: String
    let icon: String
    let subtitle: String
}

extension PaymentMethod {
    static let all: [PaymentMethod] = [
        PaymentMethod(id: "upi",  name: "UPI",  icon: "indianrupeesign.circle.fill", subtitle: "Pay via UPI apps"),
        PaymentMethod(id: "card", name: "Card", icon: "creditcard.fill",             subtitle: "Credit / Debit Card"),
        PaymentMethod(id: "cash", name: "Cash", icon: "banknote.fill",               subtitle: "Pay the driver directly"),
    ]
}
