//
//  RideInProgressView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [7 / 11]  —  Ride In Progress
// AppScreen case:  .rideInProgress
// ViewModel:       RideInProgressViewModel
//
// PURPOSE
//   Active ride screen. Shows a live (simulated) map with an animated driver
//   icon, driver info strip, ETA badge, and action buttons.
//
// FLOW
//   Entry : DriverFoundView timer expiry or "Start Ride" tap
//   Exit  : "End Ride" button → viewModel.endRide(router:) → .vehicleSelection
//           BackButton        → router.navigate(to: .driverFound)
//
// LIFECYCLE
//   .onAppear → viewModel.startAnimation() — starts infinite easeInOut
//               oscillation (driverOffset: 0 ↔ -20)
//
// UI LAYOUT  (VStack: ZStack[liveMap+overlays] + bottomPanel + RyduuTabBar)
//   liveMap         — mock map (grid + 3-segment coloured route + animated car icon)
//   topBar          — BackButton + "Ride In Progress" + bell icon (TODO: notifications)
//   driverStrip     — driver name, vehicle description, distance away
//   etaBadge        — "40 min" blue pill, centered over map
//   floatingActions — right-edge FABs: SOS (red), Chat (blue), Call (green), Chat (blue)
//   bottomPanel
//     ├─ driver card (avatar, name, vehicle)
//     ├─ "End Ride" button (darkGreen) → endRide
//     └─ "Safety Toolkit" button (outline) — TODO
//
// ANIMATION
//   driverOffset is animated with .easeInOut(duration:2).repeatForever(autoreverses:true)
//
// FR COVERAGE:  FR-19, FR-20
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct RideInProgressView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = RideInProgressViewModel()

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                liveMap
                VStack(spacing: 0) {
                    topBar
                    driverStrip
                    Spacer()
                    etaBadge
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 20)
                }
                floatingActions
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 16)
                    .padding(.top, 140)
            }

            bottomPanel

            RyduuTabBar()
        }
        .ignoresSafeArea(edges: .top)
        .onAppear { viewModel.startAnimation() }
    }

    // MARK: - Sub-views

    private var liveMap: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 200/255, green: 220/255, blue: 200/255)

                ForEach(0..<10, id: \.self) { i in
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: CGFloat(i) * 60))
                        p.addLine(to: CGPoint(x: geo.size.width, y: CGFloat(i) * 60))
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
                    path.move(to: CGPoint(x: geo.size.width * 0.35, y: 80))
                    path.addLine(to: CGPoint(x: geo.size.width * 0.45, y: geo.size.height * 0.35))
                }
                .stroke(Color.red, lineWidth: 6)

                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.45, y: geo.size.height * 0.35))
                    path.addLine(to: CGPoint(x: geo.size.width * 0.52, y: geo.size.height * 0.6))
                }
                .stroke(Color.yellow, lineWidth: 6)

                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.52, y: geo.size.height * 0.6))
                    path.addLine(to: CGPoint(x: geo.size.width * 0.55, y: geo.size.height * 0.85))
                }
                .stroke(Color.Ryduu.green, lineWidth: 6)

                Image(systemName: "car.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.Ryduu.orange)
                    .offset(
                        x: geo.size.width * 0.35 - geo.size.width * 0.5,
                        y: 80 + viewModel.driverOffset - geo.size.height * 0.5
                    )
            }
        }
        .ignoresSafeArea()
    }

    private var topBar: some View {
        HStack {
            BackButton { router.navigate(to: .driverFound) }
            Spacer()
            Text("Ride In Progress")
                .font(Font.Ryduu.heading(16))
                .foregroundStyle(Color.primary)
            Spacer()
            Button {
                // TODO: notifications
            } label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.Ryduu.orange)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 56)
        .padding(.bottom, 12)
        .background(Color.white.shadow(color: .black.opacity(0.08), radius: 4, y: 2))
    }

    private var driverStrip: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color.Ryduu.green.opacity(0.15)).frame(width: 36, height: 36)
                    Image(systemName: "person.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.Ryduu.green)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(viewModel.driver.name)
                        .font(Font.Ryduu.subheading(14))
                        .foregroundStyle(Color.primary)
                    Text(viewModel.vehicleDescription)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.Ryduu.gray2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            Text(viewModel.distanceAway)
                .font(.system(size: 12))
                .foregroundStyle(Color.Ryduu.gray1)
                .padding(.leading, 48)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.9))
    }

    private var etaBadge: some View {
        Text(viewModel.etaMinutes)
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(Color(red: 0.2, green: 0.5, blue: 0.8))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var floatingActions: some View {
        VStack(spacing: 10) {
            fabButton("SOS", color: Color.red)
            fabButton("Chat", color: Color(red: 0.2, green: 0.5, blue: 0.8))
            fabButton("Call", color: Color.Ryduu.green)
            fabButton("Chat", color: Color(red: 0.2, green: 0.5, blue: 0.8))
        }
    }

    private func fabButton(_ label: String, color: Color) -> some View {
        ZStack {
            Circle().fill(color).frame(width: 44, height: 44)
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.white)
        }
    }

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color.Ryduu.green.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: "person.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.Ryduu.green)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.driver.name)
                        .font(Font.Ryduu.subheading(14))
                        .foregroundStyle(Color.primary)
                    Text(viewModel.vehicleDescription)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.Ryduu.gray2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)

            HStack(spacing: 12) {
                Button {
                    viewModel.endRide(router: router)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                        Text("End Ride")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(Color.Ryduu.darkGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    // TODO: safety toolkit
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "shield.fill")
                            .font(.system(size: 14))
                        Text("Safety Toolkit")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color.Ryduu.darkGreen)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.Ryduu.darkGreen, lineWidth: 1.5)
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .background(Color.white.shadow(color: .black.opacity(0.08), radius: 8, y: -2))
    }
}

#Preview {
    RideInProgressView().environmentObject(AppRouter())
}
