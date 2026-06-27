//
//  DriverFoundView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [6 / 11]  —  Driver Found
// AppScreen case:  .driverFound
// ViewModel:       DriverFoundViewModel
//
// PURPOSE
//   Shows the matched driver's details and starts a 3-minute countdown.
//   Timer expiry auto-advances to ride in progress.
//
// FLOW
//   Entry : LocationSearchView — place/location selected
//   Exit  :
//     • Timer expires (remainingSeconds → 0)  → router.navigate(to: .rideInProgress)
//     • Tap timer / "Start Ride"              → proceedToRide(router:) → .rideInProgress
//     • "Cancel Ride"                         → cancelRide(router:)    → .locationSearch
//
// LIFECYCLE
//   .onAppear    → viewModel.startCountdown(router:)  — begins async countdown Task
//   .onDisappear → viewModel.cancelCountdown()        — cancels Task to avoid leaks
//
// UI LAYOUT  (ZStack: mapBackground + VStack overlay)
//   mapBackground     — mock map with two route overlays (red + green bezier)
//   driverFoundBanner — green header "Driver Found!"
//   driverCard        — avatar, badge name, ride count, driver name, star rating,
//                       vehicle description, arrival info,
//                       countdown timer (56pt monospaced, tappable → startRide)
//   actionButtons
//     • "Start Ride" (darkGreen)
//     • "Call"  (green)   — TODO: call driver
//     • "Chat"  (yellow)  — TODO: chat
//     • "Cancel Ride" (red) → cancelRide
//   "Tap To Confirm Cancellation" caption
//
// DRIVER DATA (sample)
//   Driver.sample — name: "Raju Kumar", rating: 4.8, plate: "KA 05 AB 1234"
//   badge: "Popun", rides: 245, vehicle: "Yellow Electric Scooter"
//   arrivalInfo: "Arriving In 3min - 2.1 Km Away"
//
// FR COVERAGE:  FR-15, FR-16, FR-17, FR-18
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct DriverFoundView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = DriverFoundViewModel()

    var body: some View {
        ZStack {
            mapBackground
            VStack(spacing: 0) {
                driverFoundBanner
                driverCard
                Spacer()
                actionButtons
                Text("Tap To Confirm Cancellation")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Ryduu.gray2)
                    .padding(.bottom, 32)
            }
        }
        .ignoresSafeArea(edges: .top)
        .onAppear { viewModel.startCountdown(router: router) }
        .onDisappear { viewModel.cancelCountdown() }
    }

    // MARK: - Sub-views

    private var mapBackground: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 200/255, green: 220/255, blue: 200/255)

                ForEach(0..<10, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: CGFloat(i) * 70))
                        p.addLine(to: CGPoint(x: geo.size.width, y: CGFloat(i) * 70))
                    }
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
                }
                ForEach(0..<8, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: CGFloat(i) * 55, y: 0))
                        p.addLine(to: CGPoint(x: CGFloat(i) * 55, y: geo.size.height))
                    }
                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
                }

                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.4, y: geo.size.height * 0.4))
                    path.addCurve(
                        to: CGPoint(x: geo.size.width * 0.55, y: geo.size.height * 0.75),
                        control1: CGPoint(x: geo.size.width * 0.65, y: geo.size.height * 0.5),
                        control2: CGPoint(x: geo.size.width * 0.35, y: geo.size.height * 0.65)
                    )
                }
                .stroke(Color.red, lineWidth: 5)
                .offset(y: 50)

                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.55, y: geo.size.height * 0.55))
                    path.addCurve(
                        to: CGPoint(x: geo.size.width * 0.6, y: geo.size.height * 0.75),
                        control1: CGPoint(x: geo.size.width * 0.7, y: geo.size.height * 0.6),
                        control2: CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.7)
                    )
                }
                .stroke(Color.Ryduu.green, lineWidth: 5)
                .offset(y: 50)
            }
        }
        .ignoresSafeArea()
    }

    private var driverFoundBanner: some View {
        Text("Driver Found!")
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .padding(.top, 56)
            .background(Color.Ryduu.green)
    }

    private var driverCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(Color.Ryduu.green.opacity(0.15))
                        .frame(width: 70, height: 70)
                    Image(systemName: "person.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(Color.Ryduu.green)
                        .frame(width: 70, height: 70)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.driverBadgeName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color.primary)

                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.Ryduu.green)
                        Text("\(viewModel.totalRides) Rides")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.Ryduu.gray2)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(hex: "F0F0F0"))
                    .clipShape(Capsule())
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.driver.name)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.primary)

                StarRatingDisplay(rating: viewModel.starRating)

                Text(viewModel.vehicleDescription + " - " + viewModel.driver.vehiclePlate)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Ryduu.gray2)

                Text(viewModel.arrivalInfo)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Ryduu.gray1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 6) {
                Text(viewModel.formattedTime)
                    .font(.system(size: 56, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.primary)
                Text("Tap timer to start ride")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            .padding(.vertical, 8)
            .onTapGesture {
                viewModel.proceedToRide(router: router)
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 12)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button {
                viewModel.proceedToRide(router: router)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "figure.wave")
                        .font(.system(size: 16))
                    Text("Start Ride")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color.Ryduu.darkGreen)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            HStack(spacing: 12) {
                actionBtn("Call", color: Color.Ryduu.green, icon: "phone.fill") {
                    // TODO: call driver
                }
                actionBtn("Chat", color: Color.Ryduu.yellow, icon: "message.fill") {
                    // TODO: chat
                }
                actionBtn("Cancel Ride", color: Color.red, icon: "xmark") {
                    viewModel.cancelRide(router: router)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private func actionBtn(_ label: String, color: Color, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

private struct StarRatingDisplay: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: starIcon(for: star))
                    .font(.system(size: 14))
                    .foregroundStyle(Color.Ryduu.yellow)
            }
            Text(String(format: "%.1f", rating))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.Ryduu.gray1)
                .padding(.leading, 4)
        }
    }

    private func starIcon(for position: Int) -> String {
        let full = Int(rating)
        let hasHalf = rating - Double(full) >= 0.5
        if position <= full {
            return "star.fill"
        } else if position == full + 1 && hasHalf {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }
}

#Preview {
    DriverFoundView().environmentObject(AppRouter())
}
