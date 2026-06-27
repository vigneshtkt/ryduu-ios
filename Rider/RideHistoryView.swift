import SwiftUI

struct RideHistoryView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = RideHistoryViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            content
            RyduuTabBar()
        }
        .ignoresSafeArea(edges: .top)
        .background(Color(.systemGroupedBackground))
        .task { await viewModel.load() }
    }

    // MARK: - Header

    private var header: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.Ryduu.darkGreen

                Text("Ride History")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.bottom, 16)
                    .padding(.top, geo.safeAreaInsets.top)
            }
        }
        .frame(height: 100)
    }

    // MARK: - Content

    private var content: some View {
        Group {
            if viewModel.isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else if viewModel.rides.isEmpty {
                emptyState
            } else {
                rideList
            }
        }
    }

    private var rideList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.rides) { ride in
                    RideHistoryCard(ride: ride)
                    Divider()
                        .padding(.leading, 16)
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(16)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "car.circle")
                .font(.system(size: 64))
                .foregroundColor(Color.Ryduu.gray2)
            Text("No rides yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color.Ryduu.gray1)
            Text("Your completed rides will appear here.")
                .font(.system(size: 14))
                .foregroundColor(Color.Ryduu.gray2)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 32)
    }
}

// MARK: - Ride Card

private struct RideHistoryCard: View {
    let ride: RideRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(ride.formattedDate)
                    .font(.system(size: 12))
                    .foregroundColor(Color.Ryduu.gray2)
                Spacer()
                vehicleBadge
            }

            HStack(alignment: .top, spacing: 10) {
                routeIndicator
                VStack(alignment: .leading, spacing: 6) {
                    Text(ride.from)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                    Text(ride.to)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                }
                Spacer()
                Text(ride.formattedFare)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.primary)
            }

            HStack(spacing: 6) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 13))
                    .foregroundColor(Color.Ryduu.gray2)
                Text(ride.driverName)
                    .font(.system(size: 13))
                    .foregroundColor(Color.Ryduu.gray1)
            }
        }
        .padding(16)
        .background(Color.white)
    }

    private var vehicleBadge: some View {
        Text(ride.vehicleType)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(Color.Ryduu.green)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.Ryduu.green.opacity(0.1))
            .clipShape(Capsule())
    }

    private var routeIndicator: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(Color.Ryduu.green)
                .frame(width: 8, height: 8)
            Rectangle()
                .fill(Color.Ryduu.gray2.opacity(0.4))
                .frame(width: 1.5, height: 20)
            Circle()
                .fill(Color.Ryduu.orange)
                .frame(width: 8, height: 8)
        }
        .padding(.top, 3)
    }
}

#Preview {
    RideHistoryView().environmentObject(AppRouter())
}
