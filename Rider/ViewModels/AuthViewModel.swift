import SwiftUI
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var otpDigits: [String]
    @Published var isVerifying: Bool = false
    @Published var isVerified: Bool = false
    @Published var errorMessage: String?

    init(prefilledOTP: String = "") {
        let digits = Array(prefilledOTP.filter(\.isNumber).prefix(4))
        otpDigits = (0..<4).map { i in i < digits.count ? String(digits[i]) : "" }
    }

    var isComplete: Bool {
        return otpDigits.allSatisfy { !$0.isEmpty }
    }

    func sanitizeDigit(at index: Int) {
        let digits = otpDigits[index].filter(\.isNumber)
        otpDigits[index] = String(digits.prefix(1))
    }

    func pasteOTP(_ raw: String, from startIndex: Int) {
        let digits = Array(raw.filter(\.isNumber))
        for offset in 0..<min(digits.count, 4 - startIndex) {
            otpDigits[startIndex + offset] = String(digits[offset])
        }
    }

    func resendOTP(phone: String) {
        otpDigits = ["", "", "", ""]
        errorMessage = nil
        let formatted = phone.hasPrefix("+") ? phone : "+91\(phone)"
        Task {
            do {
                if let otp = try await AuthService.shared.sendOTP(phone: formatted) {
                    pasteOTP(otp, from: 0)
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func verify(phone: String, session: UserSession) {
        guard !isVerifying, isComplete else { return }
        isVerifying = true
        errorMessage = nil
        let otp = otpDigits.joined()
        let formatted = phone.hasPrefix("+") ? phone : "+91\(phone)"
        Task {
            do {
                let tokens = try await AuthService.shared.verifyOTP(phone: formatted, otp: otp)
                print("[login] access_token : \(tokens.access_token)")
                print("[login] refresh_token: \(tokens.refresh_token)")
                KeychainService.shared.save(tokens.access_token, forKey: .accessToken)
                KeychainService.shared.save(tokens.refresh_token, forKey: .refreshToken)
                print("[login] tokens saved to Keychain ✓")
                await session.load()
                isVerified = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isVerifying = false
        }
    }
}
