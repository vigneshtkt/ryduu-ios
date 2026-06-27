import Foundation

final class AuthService {
    static let shared = AuthService()
    private init() {}

    private let client = APIClient.shared
    private let encoder = JSONEncoder()

    // MARK: - Auth

    func sendOTP(phone: String) async throws -> String? {
        struct Body: Encodable { let phone: String }
        struct Response: Decodable { let otp: String? }
        let body = try encoder.encode(Body(phone: phone))
        let response: Response = try await client.request(
            API.Auth.sendOTP, method: "POST", body: body, requiresAuth: false)
        return response.otp
    }

    func verifyOTP(phone: String, otp: String) async throws -> TokenResponse {
        struct Body: Encodable { let phone: String; let otp: String }
        let body = try encoder.encode(Body(phone: phone, otp: otp))
        return try await client.request(
            API.Auth.verifyOTP, method: "POST", body: body, requiresAuth: false)
    }

    func refreshTokens(refreshToken: String) async throws -> TokenResponse {
        struct Body: Encodable { let refresh_token: String }
        let body = try encoder.encode(Body(refresh_token: refreshToken))
        return try await client.request(
            API.Auth.refresh, method: "POST", body: body, requiresAuth: false)
    }

    // MARK: - Rider

    func getUser(userId: String) async throws -> UserResponse {
        return try await client.request(API.Users.get(id: userId), requiresAuth: false)
    }

    func getProfile() async throws -> UserResponse {
        return try await client.request(API.Rider.profile)
    }

    func updateProfile(_ update: UserUpdate) async throws -> UserResponse {
        let body = try encoder.encode(update)
        return try await client.request(API.Rider.profile, method: "PUT", body: body)
    }
}
