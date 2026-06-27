//
//  Extensions.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// ROLE
//   Shared utilities and reusable UI components used across the entire app.
//
// CONTENTS
//
//   Color(hex:)
//     Initialises a SwiftUI Color from a 3- or 6-character hex string.
//     Used wherever a one-off colour is needed that isn't in Theme.swift.
//
//   Text.ryduuLogo
//     Static computed property that returns the two-toned "Ryd"(green) +
//     "uu"(yellow) logo text. Used in SplashView and NavigationBars.
//     NOTE: Uses foregroundColor (not foregroundStyle) to allow text
//     concatenation with + operator (iOS 16 compatibility).
//
//   RyduuPrimaryButtonStyle
//     Full-width 56-pt pill button. Default colours: orange bg / white fg.
//     Accepts optional overrides:
//       background: — e.g. Color.Ryduu.darkGreen, Color.Ryduu.yellow
//       foreground: — e.g. Color.black for yellow bg buttons
//     Applied via .buttonStyle(RyduuPrimaryButtonStyle(...))
//
//   BackButton
//     Circular white-shadow chevron button for screen back navigation.
//     Takes an `action` closure. Accessibility label: "Back".
//     Used in: VehicleSelectionView, RideInProgressView, TripCompletedView.
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

// MARK: - Color hex initialiser
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 3:
            (r, g, b) = (Double((int >> 8) * 17) / 255,
                         Double((int >> 4 & 0xF) * 17) / 255,
                         Double((int & 0xF) * 17) / 255)
        case 6:
            (r, g, b) = (Double((int >> 16) & 0xFF) / 255,
                         Double((int >> 8) & 0xFF) / 255,
                         Double(int & 0xFF) / 255)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Ryduu logo text helper
extension Text {
    static var ryduuLogo: Text {
        Text("Ryd").foregroundColor(Color.Ryduu.green)
        + Text("uu").foregroundColor(Color.Ryduu.yellow)
    }
}

// MARK: - Primary button style
struct RyduuPrimaryButtonStyle: ButtonStyle {
    var background: Color = Color.Ryduu.orange
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(background.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Back button
struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 40, height: 40)
                    .shadow(color: .black.opacity(0.1), radius: 4)
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.primary)
            }
        }
        .accessibilityLabel("Back")
    }
}
