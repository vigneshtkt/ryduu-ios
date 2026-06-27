import Foundation
import Combine

@MainActor
final class UserSession: ObservableObject {
    @Published var currentUser: UserResponse?
    @Published var isLoading: Bool = false
    @Published var loadError: String?

    // MARK: - Load (authenticated)

    func load() async {
        guard KeychainService.shared.get(.accessToken) != nil else { return }
        isLoading = true
        loadError = nil
        defer { isLoading = false }
        do {
            currentUser = try await AuthService.shared.getProfile()
        } catch APIError.notAuthenticated {
            await refreshAndRetry()
        } catch {
            loadError = error.localizedDescription
        }
    }

    // MARK: - Load by user ID (public)

    func loadUser(id: String) async {
        isLoading = true
        loadError = nil
        defer { isLoading = false }
        do {
            currentUser = try await AuthService.shared.getUser(userId: id)
        } catch {
            loadError = error.localizedDescription
        }
    }

    // MARK: - Token refresh

    private func refreshAndRetry() async {
        guard let refreshToken = KeychainService.shared.get(.refreshToken) else {
            expireSession()
            return
        }
        do {
            let tokens = try await AuthService.shared.refreshTokens(refreshToken: refreshToken)
            KeychainService.shared.save(tokens.access_token, forKey: .accessToken)
            KeychainService.shared.save(tokens.refresh_token, forKey: .refreshToken)
            currentUser = try await AuthService.shared.getProfile()
        } catch {
            expireSession()
        }
    }

    private func expireSession() {
        loadError = "Session expired. Please log in again."
        logout()
    }

    // MARK: - Session

    var isLoggedIn: Bool {
        KeychainService.shared.get(.accessToken) != nil
    }

    func logout() {
        currentUser = nil
        KeychainService.shared.clearAll()
    }

    // MARK: - Convenience display values

    var displayName: String   { currentUser?.name  ?? "—" }
    var displayPhone: String  { currentUser?.phone  ?? "—" }
    var displayEmail: String  { currentUser?.email  ?? "—" }
    var walletBalance: Double { currentUser?.wallet_balance ?? 0 }
    var rating: Double        { currentUser?.rating        ?? 5.0 }
}
