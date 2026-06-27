//
//  OTPSuccessView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [4 / 11]  —  OTP Success
// AppScreen case:  .otpSuccess
// ViewModel:       none
//
// PURPOSE
//   Animated confirmation screen shown immediately after successful OTP
//   verification before the user enters the main booking flow.
//
// FLOW
//   Entry : AuthViewModel.verify(router:) → .otpSuccess
//   Exit  : "Continue" button → router.navigate(to: .locationSearch)
//
// UI ELEMENTS
//   • Cream background (Color.Ryduu.cream)
//   • Animated checkmark in two concentric circles (orange, spring animation)
//     — outer: 180pt orange.opacity(0.12) circle
//     — inner: 120pt solid orange circle
//     — checkmark: 48pt white SF Symbol
//   • Spring animation on appear: scale 0.5→1, opacity 0→1
//     (.spring(response: 0.5, dampingFraction: 0.6))
//   • "Verified!" heading (Font.Ryduu.heading(28))
//   • Subtitle confirmation text
//   • "Continue" primary button (RyduuPrimaryButtonStyle)
//
// FR COVERAGE:  FR-06
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct OTPSuccessView: View {
    @EnvironmentObject var router: AppRouter
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            Color.Ryduu.cream.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.Ryduu.orange.opacity(0.12))
                        .frame(width: 180, height: 180)
                    Circle()
                        .fill(Color.Ryduu.orange)
                        .frame(width: 120, height: 120)
                    Image(systemName: "checkmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                        .foregroundStyle(Color.white)
                        .fontWeight(.bold)
                }
                .scaleEffect(scale)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                        scale = 1
                        opacity = 1
                    }
                }

                Spacer().frame(height: 40)

                Text("Verified!")
                    .font(Font.Ryduu.heading(28))
                    .foregroundStyle(Color.primary)

                Spacer().frame(height: 12)

                Text("Your phone number has been\nsuccessfully verified.")
                    .font(Font.Ryduu.body(15))
                    .foregroundStyle(Color.Ryduu.gray1)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Spacer().frame(height: 60)

                Button("Continue") {
                    router.navigate(to: .locationSearch)
                }
                .buttonStyle(RyduuPrimaryButtonStyle())
                .padding(.horizontal, 44)

                Spacer()
            }
        }
    }
}

#Preview {
    OTPSuccessView().environmentObject(AppRouter())
}
