//
//  OTPView.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// SCREEN  [3 / 11]  —  OTP Verification
// AppScreen case:  .otp
// ViewModel:       AuthViewModel
//
// FLOW
//   Entry : LoginView → sendOTP success (otpCode pre-filled from API response)
//   Exit  : "Verify OTP" → router.navigate(to: .otpSuccess)
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI
import Combine

struct OTPView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var session: UserSession
    @StateObject private var viewModel: AuthViewModel
    @FocusState private var focusedIndex: Int?
    @State private var countdown: Int = 28
    @State private var successScale: CGFloat = 0.4
    @State private var successOpacity: Double = 0

    init(otpCode: String = "") {
        _viewModel = StateObject(wrappedValue: AuthViewModel(prefilledOTP: otpCode))
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                logoHeader

                Spacer().frame(height: 48)

                VStack(spacing: 10) {
                    Text("Verify Your Number")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Color.primary)

                    Text("Enter the 4-digit OTP sent to\n+91 \(formattedPhone(router.pendingPhone))")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.Ryduu.gray1)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 40)

                Spacer().frame(height: 36)

                HStack(spacing: 14) {
                    ForEach(0..<4, id: \.self) { index in
                        OTPBox(
                            digit: $viewModel.otpDigits[index],
                            isFocused: focusedIndex == index
                        )
                        .focused($focusedIndex, equals: index)
                        .onChange(of: viewModel.otpDigits[index]) { newVal in
                            let digits = newVal.filter(\.isNumber)
                            if digits.count > 1 {
                                viewModel.pasteOTP(digits, from: index)
                                focusedIndex = min(index + digits.count, 3)
                            } else {
                                viewModel.sanitizeDigit(at: index)
                                if !viewModel.otpDigits[index].isEmpty, index < 3 {
                                    focusedIndex = index + 1
                                }
                            }
                        }
                    }
                }

                Spacer().frame(height: 12)

                if let err = viewModel.errorMessage {
                    Text(err)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 44)
                }

                Spacer()

                bottomButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        if viewModel.isVerified {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .transition(.opacity)
            successPopup
        }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.isVerified)
        .onAppear {
            let filled = viewModel.otpDigits.filter { !$0.isEmpty }.count
            focusedIndex = filled < 4 ? filled : 3
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            if countdown > 0 { countdown -= 1 }
        }
    }

    // MARK: - Sub-views

    private var logoHeader: some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.Ryduu.cream)
                        .frame(width: 64, height: 64)
                    Image("SplashMascot")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 54, height: 54)
                }

                (
                    Text("Ryd").foregroundColor(Color.Ryduu.green)
                    + Text("uu").foregroundColor(Color.Ryduu.yellow)
                )
                .font(.system(size: 36, weight: .bold))
                .italic()
            }

            Text("Just Chill,Just Ride.")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.primary)
        }
        .padding(.top, 60)
    }

    private var bottomButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    viewModel.resendOTP(phone: router.pendingPhone)
                    countdown = 28
                    focusedIndex = 0
                } label: {
                    Text("Resend OTP")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(countdown > 0
                                    ? Color.Ryduu.yellow.opacity(0.5)
                                    : Color.Ryduu.yellow)
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                }
                .disabled(countdown > 0)

                Text("\(countdown) Sec")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 26))
                    .overlay(
                        RoundedRectangle(cornerRadius: 26)
                            .stroke(Color.gray.opacity(0.25), lineWidth: 1)
                    )
            }

            Button(viewModel.isVerifying ? "Verifying…" : "Verify OTP") {
                viewModel.verify(phone: router.pendingPhone, session: session)
            }
            .disabled(!viewModel.isComplete || viewModel.isVerifying)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background((!viewModel.isComplete || viewModel.isVerifying)
                        ? Color.Ryduu.yellow.opacity(0.5)
                        : Color.Ryduu.yellow)
            .clipShape(RoundedRectangle(cornerRadius: 26))
        }
    }

    private var successPopup: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.Ryduu.orange.opacity(0.12))
                    .frame(width: 100, height: 100)
                Circle()
                    .fill(Color.Ryduu.orange)
                    .frame(width: 70, height: 70)
                Image(systemName: "checkmark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .fontWeight(.bold)
                    .foregroundStyle(Color.white)
            }
            .scaleEffect(successScale)
            .opacity(successOpacity)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) {
                    successScale = 1
                    successOpacity = 1
                }
            }

            Text("OTP Verified!")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.primary)

            Text("Your number has been\nsuccessfully verified.")
                .font(.system(size: 14))
                .foregroundStyle(Color.Ryduu.gray1)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button("Continue to Home") {
                router.navigate(to: .locationSearch)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.Ryduu.yellow)
            .clipShape(RoundedRectangle(cornerRadius: 24))
        }
        .padding(28)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.15), radius: 20)
        .padding(.horizontal, 40)
        .transition(.scale(scale: 0.85).combined(with: .opacity))
    }

    private func formattedPhone(_ phone: String) -> String {
        guard phone.count == 10 else { return phone }
        return "\(phone.prefix(4)) \(phone.suffix(6))"
    }
}

private struct OTPBox: View {
    @Binding var digit: String
    var isFocused: Bool

    var body: some View {
        TextField("", text: $digit)
            .keyboardType(.numberPad)
            .textContentType(.oneTimeCode)
            .multilineTextAlignment(.center)
            .font(.system(size: 24, weight: .bold))
            .foregroundStyle(Color.primary)
            .frame(width: 64, height: 64)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isFocused ? Color.blue : Color.gray.opacity(0.3),
                        lineWidth: isFocused ? 2 : 1
                    )
            )
    }
}

#Preview {
    OTPView()
        .environmentObject(AppRouter())
        .environmentObject(UserSession())
}
