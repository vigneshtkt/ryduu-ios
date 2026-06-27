//
//  LoginView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [2 / 11]  —  Login
// AppScreen case:  .login
// ViewModel:       none (direct router navigation)
//
// PURPOSE
//   Entry point for user authentication. Presents the Ryduu brand and
//   two CTA buttons to begin the OTP login flow.
//
// FLOW
//   Entry : Auto-advance from .splash (2.5 s)
//   Exit  : Both buttons navigate to .otp
//           • "Continue With Mobile"  → router.navigate(to: .otp)
//           • "Login With OTP"        → router.navigate(to: .otp)
//
// UI ELEMENTS
//   • White background
//   • "LoginMascot" image asset — pixel-perfect Figma crop:
//       container: 349×367 pt (27pt leading margin)
//       image scaled to 222.55% × 141.18% with 14.53% upward overflow
//   • Two-toned "Ryduu" logo (97pt bold italic, tracking -7.76)
//   • Tagline: "Just Chill, Just Ride."
//   • Yellow primary CTA: "Continue With Mobile"
//   • Outlined secondary CTA: "Login With OTP"
//
// LAYOUT NOTES
//   Uses GeometryReader for safe-area-aware top padding.
//   imageAspect / imageScaleW / imageScaleH / imageOffsetRatio are derived
//   from Figma frame dimensions — do not change without re-measuring.
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

struct LoginView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = LoginViewModel()

    // Figma frame: 402 wide, image container 349×367 starting at x=27, y=102
    private let imageAspect: CGFloat = 367.0 / 349.0   // ← was (367/349) = integer 1
    private let imageScaleW: CGFloat = 2.2255           // 222.55% of container width
    private let imageScaleH: CGFloat = 1.4118           // 141.18% of container height
    private let imageOffsetRatio: CGFloat = 0.1453      // 14.53% overflow above container

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Color.white.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Safe-area-aware top padding
                    let topInset = geo.safeAreaInsets.top
                    let imageWidth  = geo.size.width - 54           // 27pt margin each side
                    let imageHeight = imageWidth * imageAspect       // correct float ratio

                    // Mascot — overflow-hidden crop matching Figma spec
                    Image("LoginMascot")
                        .resizable()
                        .scaledToFill()
                        .frame(width: imageWidth * imageScaleW,
                               height: imageHeight * imageScaleH)
                        .offset(y: -imageHeight * imageOffsetRatio)
                        .frame(width: imageWidth, height: imageHeight, alignment: .topLeading)
                        .clipped()
                        .padding(.leading, 27)
                        .padding(.top, max(topInset, 44))           // respect safe area
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Logo + tagline
                    VStack(spacing: 0) {
                        (
                            Text("Ryd").foregroundColor(Color.Ryduu.green)
                            + Text("uu").foregroundColor(Color.Ryduu.yellow)
                        )
                        .font(.system(size: 97, weight: .bold))
                        .italic()
                        .tracking(-7.76)
                        .frame(height: 125)

                        Text("Just Chill,Just Ride.")
                            .font(.system(size: 24, weight: .medium))
                            .tracking(-1.2)
                            .foregroundStyle(Color.primary)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .frame(width: 315)
                    .multilineTextAlignment(.center)
                    .padding(.leading, 44)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer().frame(height: 36)

                    // Buttons
                    VStack(spacing: 14) {
                        HStack(spacing: 0) {
                            Text("+91")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(Color.primary)
                                .padding(.leading, 16)
                            Rectangle()
                                .fill(Color.gray.opacity(0.35))
                                .frame(width: 1, height: 22)
                                .padding(.horizontal, 12)
                            TextField("Mobile Number", text: $viewModel.phoneNumber)
                                .keyboardType(.numberPad)
                                .font(.system(size: 16))
                                .onChange(of: viewModel.phoneNumber) { newVal in
                                    let digits = newVal.filter(\.isNumber)
                                    viewModel.phoneNumber = String(digits.prefix(10))
                                }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.Ryduu.inputBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        if let err = viewModel.errorMessage {
                            Text(err)
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button(viewModel.isLoading ? "Sending OTP…" : "Continue With Mobile") {
                            viewModel.sendOTP(router: router)
                        }
                        .disabled(viewModel.isLoading)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(viewModel.isLoading
                                    ? Color.Ryduu.yellow.opacity(0.6)
                                    : Color.Ryduu.yellow)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        Button("Login With OTP") {
                            viewModel.sendOTP(router: router)
                        }
                        .disabled(viewModel.isLoading)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black, lineWidth: 1)
                        )
                    }
                    .frame(width: 311)
                    .padding(.leading, 44)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer()
                }
            }
        }
    }
}

#Preview {
    LoginView().environmentObject(AppRouter())
}
