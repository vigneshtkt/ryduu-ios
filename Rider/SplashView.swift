//
//  SplashView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [1 / 11]  —  Splash
// AppScreen case:  .splash
// ViewModel:       none
//
// PURPOSE
//   Branded launch screen shown while the app initialises.
//
// FLOW
//   Entry : App launch (ContentView.task fires 2.5 s sleep)
//   Exit  : Auto-advances to .login after 2.5 seconds
//           (timer lives in ContentView, not here)
//
// UI ELEMENTS
//   • Dark-green full-screen background (Color.Ryduu.darkGreen)
//   • "SplashMascot" image asset (88% of screen width)
//   • Two-toned Ryduu logo (Text.ryduuLogo, 90pt bold italic)
//   • Tagline: "Just Chill, Just Ride." (Font.Ryduu.heading(22), white)
//
// CONSTRAINTS
//   Uses GeometryReader for layout — do NOT use UIScreen.main.bounds (deprecated iOS 16).
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct SplashView: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.Ryduu.darkGreen.ignoresSafeArea()
                VStack(spacing: 0) {
                    Spacer()
                    Image("SplashMascot")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.88)
                    Spacer().frame(height: 8)
                    Text.ryduuLogo
                        .font(.system(size: 90, weight: .bold))
                        .italic()
                    Spacer().frame(height: 4)
                    Text("Just Chill, Just Ride.")
                        .font(Font.Ryduu.heading(22))
                        .foregroundStyle(Color.white)
                    Spacer()
                }
            }
        }
    }
}

#Preview {
    SplashView()
}
