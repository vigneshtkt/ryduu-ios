//
//  WalletView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [11 / 11]  —  Wallet
// AppScreen case:  .wallet
// ViewModel:       WalletViewModel
//
// PURPOSE
//   In-app wallet hub. Displays current balance, quick top-up shortcuts, and
//   full transaction history. Accessible from the tab bar on any post-login screen.
//
// FLOW
//   Entry : RateDriverView "Submit Rating" / "Skip"
//           OR tab bar "Wallet" tap from any tab-bar screen
//   Exit  : Tab bar "Ride" tap → .locationSearch
//           (no other explicit outgoing navigation in v1.0)
//
// UI LAYOUT  (VStack: walletHeader + ScrollView[quickAdd+transactions] + RyduuTabBar)
//   walletHeader
//     ├─ "Wallet" title (darkGreen bg)
//     ├─ formatted balance (large white text, e.g. "₹ 1,250.00")
//     ├─ "Available Balance" label
//     └─ "+ Add Money" yellow button (TODO: add money flow)
//   quickAddSection
//     ├─ "Quick Add" + "Transaction History" header
//     └─ horizontal scroll of QuickAddCard (₹100, ₹250, ₹500, ₹1000)
//   transactionSection
//     ├─ transaction rows (TransactionRow) — debit: red, credit: green
//     └─ "View All Transactions" button (TODO)
//
// QUICK ADD OPTIONS
//   ₹100  (gray bg), ₹250 (light purple), ₹500 (light green), ₹1000 (light orange)
//
// TRANSACTION TYPES
//   .debit  — trip payments   — red amount "-₹X"
//   .credit — wallet top-ups  — green amount "+₹X"
//
// FR COVERAGE:  FR-27, FR-28, FR-29, FR-30
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct WalletView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = WalletViewModel()

    var body: some View {
        VStack(spacing: 0) {
            walletHeader
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    quickAddSection
                    Divider()
                    transactionSection
                }
                .background(Color.white)
                .padding(.bottom, 16)
            }
            .background(Color.white)
            RyduuTabBar()
        }
        .ignoresSafeArea(edges: .top)
        .background(Color.Ryduu.darkGreen)
        .onAppear { viewModel.loadProfile() }
    }

    // MARK: - Sub-views

    private var walletHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Wallet")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.white)
                .padding(.top, 60)

            Text(viewModel.formattedBalance)
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(Color.white)

            Text("Available Balance")
                .font(.system(size: 14))
                .foregroundStyle(Color.white.opacity(0.8))

            Button("+ Add Money") {
                // TODO: add money flow
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.black)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.Ryduu.yellow)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.top, 4)
            .padding(.bottom, 20)
        }
        .padding(.horizontal, 20)
        .background(Color.Ryduu.darkGreen)
    }

    private var quickAddSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Quick Add")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.primary)
                Spacer()
                Text("Transaction History")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.quickAddOptions) { option in
                        QuickAddCard(option: option) {
                            viewModel.addMoney(option.amount)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 20)
        }
    }

    private var transactionSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Transaction History")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.primary)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 12)

            VStack(spacing: 0) {
                ForEach(viewModel.transactions) { tx in
                    TransactionRow(transaction: tx)
                    Divider().padding(.leading, 64)
                }
            }

            Button("View All Transactions") {
                // TODO: full transactions list
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Color.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
    }
}

private struct QuickAddCard: View {
    let option: QuickAddOption
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.5))
                        .frame(width: 32, height: 32)
                    Text("₹")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.primary)
                }
                Text("₹\(option.amount)")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.primary)
            }
            .padding(16)
            .frame(width: 100)
            .background(option.background)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}

private struct TransactionRow: View {
    let transaction: Transaction

    private var isDebit: Bool { return transaction.type == .debit }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(isDebit ? Color.red.opacity(0.1) : Color.Ryduu.green.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: transaction.icon)
                    .font(.system(size: 20))
                    .foregroundStyle(isDebit ? Color.red.opacity(0.7) : Color.Ryduu.green)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primary)
                Text(transaction.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Ryduu.gray2)
            }

            Spacer()

            Text(transaction.formattedAmount)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isDebit ? Color.red : Color.Ryduu.green)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

#Preview {
    WalletView().environmentObject(AppRouter())
}
