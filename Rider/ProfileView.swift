import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var session: UserSession

    private let menuItems: [(icon: String, label: String)] = [
        ("clock.arrow.circlepath",                  "My Rides"),
        ("wallet.pass.fill",                        "Wallet & Payments"),
        ("mappin.and.ellipse",                      "Saved Places"),
        ("arrow.triangle.swap",                     "Favorite Routes"),
        ("phone.fill",                              "Emergency SOS Contact"),
        ("questionmark.circle",                     "Help & Support"),
        ("gearshape",                               "Settings"),
        ("rectangle.portrait.and.arrow.right",      "Logout"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerSection
                    profileBody
                }
            }
            RyduuTabBar()
        }
        .background(Color.white)
        .ignoresSafeArea(edges: .top)
        .task {
            if session.currentUser == nil {
                await session.load()
            }
        }
        .alert("Error", isPresented: .constant(session.loadError != nil), actions: {
            Button("OK") { session.loadError = nil }
        }, message: {
            Text(session.loadError ?? "")
        })
    }

    // MARK: - Header (green zone + avatar)

    private var headerSection: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.Ryduu.darkGreen

                VStack(spacing: 0) {
                    topBar
                        .padding(.top, geo.safeAreaInsets.top + 12)

                    Spacer().frame(height: 16)

                    avatar
                        .padding(.bottom, -44)
                }
            }
        }
        .frame(height: 200)
    }

    private var topBar: some View {
        HStack {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Color.white)

            Spacer()

            Text("Profile")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.white)

            Spacer()

            Image(systemName: "bell.fill")
                .font(.system(size: 20))
                .foregroundStyle(Color.white)
        }
        .padding(.horizontal, 20)
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(Color.Ryduu.yellow)
                .frame(width: 96, height: 96)
            Circle()
                .fill(Color.white)
                .frame(width: 88, height: 88)
            Image(systemName: "person.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .foregroundStyle(Color.Ryduu.gray1)
        }
    }

    // MARK: - White body

    private var profileBody: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 56)

            Text(session.displayName)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.primary)

            Spacer().frame(height: 4)

            Text(session.displayPhone)
                .font(.system(size: 15))
                .foregroundStyle(Color.Ryduu.gray1)

            Spacer().frame(height: 20)

            editProfileButton

            Spacer().frame(height: 16)

            statsRow

            Spacer().frame(height: 8)

            menuList
        }
        .background(Color.white)
    }

    private var editProfileButton: some View {
        Button("Edit Profile") { }
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.Ryduu.green)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 20)
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            statCell(label: "Total Rides",    value: "87")
            Divider().frame(height: 44)
            statCell(label: "Total Distance", value: "1500 Km")
            Divider().frame(height: 44)
            statCell(label: "Total Saved",    value: "$1,240")
        }
        .padding(.vertical, 14)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.18), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Color.Ryduu.gray1)
                .multilineTextAlignment(.center)
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.primary)
        }
        .frame(maxWidth: .infinity)
    }

    private var menuList: some View {
        VStack(spacing: 0) {
            ForEach(menuItems.indices, id: \.self) { i in
                let item = menuItems[i]
                menuRow(icon: item.icon, label: item.label) {
                    if item.label == "Logout" {
                        session.logout()
                        router.navigate(to: .login)
                    } else if item.label == "Wallet & Payments" {
                        router.navigate(to: .wallet)
                    }
                }
                if i < menuItems.count - 1 {
                    Divider().padding(.leading, 56)
                }
            }
        }
        .padding(.top, 8)
    }

    private func menuRow(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(label == "Logout" ? Color.red : Color.primary)
                    .frame(width: 24)

                Text(label)
                    .font(.system(size: 15))
                    .foregroundStyle(label == "Logout" ? Color.red : Color.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppRouter())
        .environmentObject(UserSession())
}
