// Models/Transaction.swift
// Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// MODEL — Transaction  +  TransactionType
//
// PURPOSE
//   Represents a single wallet transaction entry shown in WalletView.
//   Conforms to Identifiable using an explicit String id.
//
// USED BY
//   WalletViewModel / WalletView  (Screen 11)
//
// TransactionType  (enum)
//   .debit   — money leaving wallet (e.g. trip payment) — displayed in red  "-₹X"
//   .credit  — money entering wallet (e.g. top-up)      — displayed in green "+₹X"
//
// FIELDS
//   id:       String           — stable unique identifier
//   title:    String           — transaction description
//   subtitle: String           — category label (e.g. "Popular", "Refund")
//   amount:   Int              — amount in INR
//   type:     TransactionType  — .debit or .credit
//   icon:     String           — SF Symbol name for the row icon
//
// COMPUTED
//   formattedAmount  — "-₹{n}" for debit, "+₹{n}" for credit
//
// SAMPLES  (Transaction.samples)
//   t1 — "Trip Payment To Rajesh Kumar"  .debit  ₹145  person.circle.fill
//   t2 — "Wallet Top-Up"                 .credit ₹250  creditcard.fill
//   t3 — "Wallet Top-Up"                 .credit ₹250  indianrupeesign.circle.fill
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

enum TransactionType {
    case debit, credit
}

struct Transaction: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let amount: Int
    let type: TransactionType
    let icon: String

    var formattedAmount: String {
        switch type {
        case .debit:  return "-₹\(amount)"
        case .credit: return "+₹\(amount)"
        }
    }
}

extension Transaction {
    static let samples: [Transaction] = [
        Transaction(id: "t1", title: "Trip Payment To Rajesh Kumar", subtitle: "Popular",
                    amount: 145, type: .debit,  icon: "person.circle.fill"),
        Transaction(id: "t2", title: "Wallet Top-Up", subtitle: "Refund",
                    amount: 250, type: .credit, icon: "creditcard.fill"),
        Transaction(id: "t3", title: "Wallet Top-Up", subtitle: "Refund",
                    amount: 250, type: .credit, icon: "indianrupeesign.circle.fill"),
    ]
}
