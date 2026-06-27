import SwiftUI
import Combine

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var phoneNumber: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    func sendOTP(router: AppRouter) {
        let digits = phoneNumber.filter(\.isNumber)
        let tenDigit: String
        if digits.count == 12 && digits.hasPrefix("91") {
            tenDigit = String(digits.dropFirst(2))
        } else if digits.count == 10 {
            tenDigit = digits
        } else {
            errorMessage = "Enter a valid 10-digit mobile number."
            return
        }

        isLoading = true
        errorMessage = nil
        let formatted = "+91\(tenDigit)"
        Task {
            do {
                let otp = try await AuthService.shared.sendOTP(phone: formatted)
                router.pendingPhone = tenDigit
                router.pendingOTP = otp ?? ""
                router.navigate(to: .otp)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
