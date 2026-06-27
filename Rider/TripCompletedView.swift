//
//  TripCompletedView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [9 / 11]  —  Trip Completed
// AppScreen case:  .tripCompleted
// ViewModel:       TripCompletedViewModel
//
// PURPOSE
//   Post-ride summary screen. Shows trip stats, itemised fare, payment method
//   selector, and CTA buttons for paying or rating the driver.
//
// FLOW
//   Entry : VehicleSelectionView "Confirm Ride" → .tripCompleted
//   Exit  :
//     • "Pay Now ₹X"    → viewModel.pay(router:)        → .rateDriver
//     • "Rate Driver"   → viewModel.rateDriver(router:) → .rateDriver
//     • "+ Add Money"   → router.navigate(to: .wallet)  (inline)
//     • BackButton      → router.navigate(to: .vehicleSelection)
//
// UI LAYOUT  (VStack: greenHeader + ScrollView[tripStatsCard+paymentCard] + RyduuTabBar)
//   greenHeader      — Ryduu wordmark, "Trip Completed!", driver name
//   tripStatsCard
//     ├─ distance / duration stats row
//     ├─ pickup + drop-off times
//     ├─ fare rows: Base Fare, Distance, Tip
//     ├─ mini map placeholder
//     └─ Total fare (large green)
//   paymentCard
//     ├─ wallet balance + "+ Add Money" link
//     ├─ payment selector tabs: Cash | UPI | Wallet (segmented)
//     ├─ "Pay Now ₹{total}" button (darkGreen)
//     └─ "Rate Driver" button (yellow)
//
// TRIP DATA (sample)
//   driver: "Rajesh Kumar", distance: 12.5 km, duration: 28 min
//   pickup: 10:15 AM, dropoff: 10:43 AM
//   baseFare: ₹100, distanceFare: ₹25, tip: ₹25  → total: ₹150
//   walletBalance: ₹145
//
// FR COVERAGE:  FR-21, FR-22, FR-23
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct TripCompletedView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = TripCompletedViewModel()

    var body: some View {
        VStack(spacing: 0) {
            greenHeader
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    tripStatsCard
                    Spacer().frame(height: 1)
                    paymentCard
                }
                .padding(.bottom, 16)
            }
            RyduuTabBar()
        }
        .ignoresSafeArea(edges: .top)
        .background(Color(hex: "F0F0F0"))
    }

    // MARK: - Sub-views

    private var greenHeader: some View {
        VStack(spacing: 8) {
            HStack {
                BackButton { router.navigate(to: .vehicleSelection) }
                Spacer()
                Text("Ryduu")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.white)
                Spacer()
                Color.clear.frame(width: 40)
            }
            .padding(.horizontal, 20)
            .padding(.top, 56)

            Text("Trip Completed!")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.white)

            HStack(spacing: 8) {
                Text("Your Ride With \(viewModel.driverName)")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.white.opacity(0.9))
                ZStack {
                    Circle().fill(Color.Ryduu.green.opacity(0.4)).frame(width: 28, height: 28)
                    Image(systemName: "person.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.white)
                }
            }
            .padding(.bottom, 16)
        }
        .background(Color.Ryduu.darkGreen)
    }

    private var tripStatsCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text(viewModel.formattedDistance)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.primary)
                    Color.clear.frame(height: 0)
                }
                .frame(maxWidth: .infinity)
                Divider().frame(height: 40)
                VStack(spacing: 4) {
                    Text(viewModel.formattedDuration)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.primary)
                    Color.clear.frame(height: 0)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 16)

            Divider().padding(.horizontal, 20)

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    tripTimeRow("Pickup Time", viewModel.pickupTime)
                    tripTimeRow("Drop-Off", viewModel.dropoffTime)
                    Spacer().frame(height: 8)
                    fareRow("Base Fare", "₹\(viewModel.baseFare)")
                    fareRow("Distance(\(viewModel.formattedDistance))", "₹\(viewModel.distanceFare)")
                    fareRow("Tip", "₹\(viewModel.tip)")
                }
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: "E0F2E0"))
                        .frame(width: 90, height: 70)
                    Image(systemName: "map.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color.Ryduu.green)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Divider().padding(.horizontal, 20).padding(.top, 12)

            HStack {
                Text("Total")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.primary)
                Spacer()
                Text(viewModel.formattedTotal)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Color.Ryduu.green)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(Color.white)
    }

    private func tripTimeRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(Color.Ryduu.gray2)
            Text(value)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.primary)
        }
    }

    private func fareRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(Color.Ryduu.gray1)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.primary)
        }
    }

    private var paymentCard: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Wallet: ₹\(viewModel.walletBalance) Available")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.primary)
                Spacer()
                Button("+ Add Money") {
                    router.navigate(to: .wallet)
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.Ryduu.green)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            Divider().padding(.horizontal, 20)

            HStack(spacing: 0) {
                ForEach(PaymentOption.allCases, id: \.rawValue) { option in
                    Button {
                        viewModel.selectedPayment = option
                    } label: {
                        Text(option.rawValue)
                            .font(.system(size: 14, weight: viewModel.selectedPayment == option ? .semibold : .regular))
                            .foregroundStyle(viewModel.selectedPayment == option ? Color.white : Color.primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(viewModel.selectedPayment == option ? Color.Ryduu.green : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .padding(4)
            .background(Color(hex: "F0F0F0"))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            HStack(spacing: 12) {
                Button("Pay Now  \(viewModel.formattedTotal)") {
                    viewModel.pay(router: router)
                }
                .buttonStyle(RyduuPrimaryButtonStyle(background: Color.Ryduu.darkGreen))

                Button("Rate Driver") {
                    viewModel.rateDriver(router: router)
                }
                .buttonStyle(RyduuPrimaryButtonStyle(background: Color.Ryduu.yellow, foreground: Color.black))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Color.white)
    }
}

#Preview {
    TripCompletedView().environmentObject(AppRouter())
}
