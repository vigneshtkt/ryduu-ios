//
//  WalletViewModel.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// VIEWMODEL FOR  WalletView  (Screen [11 / 11])
//
// STATE
//   balance: Int  — current wallet balance in INR (default: ₹1250)
//
// DATA
//   transactions       — Transaction.samples (3 mock entries: 2 credits, 1 debit)
//   quickAddOptions    — [QuickAddOption] with amounts ₹100/250/500/1000
//
// COMPUTED
//   formattedBalance   — "₹ 1,250.00" using NumberFormatter (.decimal style)
//
// ACTIONS
//   addMoney(_ amount:) — balance += amount (stub; production: API call)
//
// QUICK ADD OPTION COLOURS
//   ₹100  → F5F5F5 (light gray)
//   ₹250  → EDE7F6 (light purple)
//   ₹500  → E8F5E9 (light green)
//   ₹1000 → FFF3E0 (light orange)
//
// FLOW TRANSITIONS
//   No outgoing navigation — tab bar handles all exit routes.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI
import Combine

struct QuickAddOption: Identifiable {
    let id: String
    let amount: Int
    let background: Color
}

@MainActor
final class WalletViewModel: ObservableObject {
    @Published var balance: Int = 0

    let transactions: [Transaction] = Transaction.samples

    let quickAddOptions: [QuickAddOption] = [
        QuickAddOption(id: "100",  amount: 100,  background: Color(hex: "F5F5F5")),
        QuickAddOption(id: "250",  amount: 250,  background: Color(hex: "EDE7F6")),
        QuickAddOption(id: "500",  amount: 500,  background: Color(hex: "E8F5E9")),
        QuickAddOption(id: "1000", amount: 1000, background: Color(hex: "FFF3E0")),
    ]

    var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return "₹ \(formatter.string(from: NSNumber(value: balance)) ?? "\(balance).00")"
    }

    func loadProfile() {
        Task {
            do {
                let profile = try await AuthService.shared.getProfile()
                balance = Int(profile.wallet_balance)
            } catch {
                // keep existing balance on failure
            }
        }
    }

    func addMoney(_ amount: Int) {
        balance += amount
    }
}
