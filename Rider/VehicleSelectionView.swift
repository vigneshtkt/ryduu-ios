//
//  VehicleSelectionView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [8 / 11]  —  Vehicle Selection
// AppScreen case:  .vehicleSelection
// ViewModel:       VehicleSelectionViewModel
//
// PURPOSE
//   Lets the rider choose a vehicle category and review fare breakdown before
//   confirming the ride.
//
// FLOW
//   Entry : RideInProgressView "End Ride" → .vehicleSelection
//   Exit  : "Confirm Ride - ₹X" button → viewModel.confirmRide(router:)
//             → router.navigate(to: .tripCompleted)
//
// UI LAYOUT  (VStack: ZStack[mapPreview+topBar] + vehicleSheet + RyduuTabBar)
//   mapPreview     — mock map (grid + bezier route, mapGreen bg)
//   topBar         — BackButton (→ .rideInProgress) + "Choose A Ride" title
//   vehicleSheet
//     ├─ header          "Vehicle Selection"
//     ├─ vehicleScroll   horizontal scroll of VehicleCard items
//     ├─ fareBreakdown   base / distance / waiting rows
//     └─ confirmButton   dynamic label shows selected price
//   RyduuTabBar
//
// VEHICLE OPTIONS  (VehicleOption.all)
//   Bike   — etaMinutes:4, priceRupees: nil (metered)
//   Car    — etaMinutes:4, priceRupees: 89
//   CAB    — etaMinutes:6, priceRupees: 120
//   Sedan  — etaMinutes:8, priceRupees: 150
//
// TRAFFIC INFO
//   trafficETA:   "9 min"        trafficLabel: "Heavy traffic"
//   destination:  "Tirunelveli"
//
// FR COVERAGE:  FR-10, FR-11, FR-12, FR-13, FR-14
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct VehicleSelectionView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = VehicleSelectionViewModel()

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                mapPreview
                topBar
            }
            .frame(height: 260)

            vehicleSheet

            RyduuTabBar()
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - Sub-views

    private var mapPreview: some View {
        GeometryReader { geo in
            ZStack {
                Color.Ryduu.mapGreen

                ForEach(0..<8, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: CGFloat(i) * 50))
                        p.addLine(to: CGPoint(x: geo.size.width, y: CGFloat(i) * 50))
                    }
                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
                }
                ForEach(0..<8, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: CGFloat(i) * 55, y: 0))
                        p.addLine(to: CGPoint(x: CGFloat(i) * 55, y: geo.size.height))
                    }
                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
                }

                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.3, y: 80))
                    path.addCurve(
                        to: CGPoint(x: geo.size.width * 0.6, y: geo.size.height - 20),
                        control1: CGPoint(x: geo.size.width * 0.5, y: 130),
                        control2: CGPoint(x: geo.size.width * 0.4, y: geo.size.height - 60)
                    )
                }
                .stroke(Color.blue.opacity(0.8), lineWidth: 5)

                // Destination chip
                HStack(spacing: 6) {
                    Image(systemName: "mappin.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white)
                    Text(viewModel.destination)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.Ryduu.darkGreen)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .offset(x: -geo.size.width * 0.15, y: -geo.size.height * 0.1)

                // Traffic ETA badge
                HStack(spacing: 6) {
                    Image(systemName: "car.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(viewModel.trafficETA)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.white)
                        Text(viewModel.trafficLabel)
                            .font(.system(size: 10))
                            .foregroundStyle(Color.white.opacity(0.85))
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.orange)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .offset(x: geo.size.width * 0.12, y: -20)
            }
        }
    }

    private var topBar: some View {
        HStack {
            BackButton { router.navigate(to: .rideInProgress) }
            Spacer()
            Text("Choose A Ride")
                .font(Font.Ryduu.heading(16))
                .foregroundStyle(Color.primary)
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 36, height: 36)
                    .shadow(color: .black.opacity(0.1), radius: 4)
                Image(systemName: "person.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.Ryduu.green)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 56)
        .padding(.bottom, 12)
        .background(
            Color.white.opacity(0.92)
                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        )
    }

    private var vehicleSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Vehicle Selection")
                .font(Font.Ryduu.heading(16))
                .foregroundStyle(Color.primary)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)

            vehicleScroll

            fareBreakdown

            confirmButton
        }
        .background(Color.white)
    }

    private var vehicleScroll: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(viewModel.vehicles) { vehicle in
                    VehicleCard(
                        vehicle: vehicle,
                        fare: viewModel.currentFare,
                        isSelected: viewModel.selectedVehicleID == vehicle.id
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) { viewModel.select(vehicle) }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private var fareBreakdown: some View {
        Group {
            if let fare = viewModel.currentFare {
                VStack(spacing: 0) {
                    HStack {
                        Text("Fares Breakdown")
                            .font(Font.Ryduu.subheading(14))
                            .foregroundStyle(Color.primary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.Ryduu.gray2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)

                    fareRow("Distance", fare.formattedDistance)
                    fareRow("ETA",      fare.formattedETA)
                    fareRow("Total",    fare.formattedFare)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.18), lineWidth: 1))
                .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
        }
    }

    private func fareRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(Font.Ryduu.body(13))
                .foregroundStyle(Color.Ryduu.gray1)
            Spacer()
            Text(value)
                .font(Font.Ryduu.body(13))
                .foregroundStyle(Color.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 7)
    }

    private var confirmButton: some View {
        Button(viewModel.confirmButtonTitle) {
            viewModel.confirmRide(router: router)
        }
        .buttonStyle(RyduuPrimaryButtonStyle(background: Color.Ryduu.darkGreen))
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 12)
    }
}

private struct VehicleCard: View {
    let vehicle: VehicleOption
    let fare: FareBreakdown?
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(vehicle.assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 50)
                    .padding(.horizontal, 8)
                    .padding(.top, 6)

                Text(vehicle.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.primary)

                Text(fare?.formattedETA ?? vehicle.formattedETA)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Ryduu.gray2)

                if let fare = fare {
                    Text(fare.formattedFare)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.Ryduu.green)
                } else if let price = vehicle.priceRupees {
                    Text("₹\(price)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.Ryduu.green)
                }
            }
            .frame(width: 125, height: 123)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? Color.Ryduu.green : Color.gray.opacity(0.2),
                        lineWidth: isSelected ? 2.5 : 1
                    )
            )
            .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VehicleSelectionView().environmentObject(AppRouter())
}
