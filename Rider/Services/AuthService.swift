import Foundation

enum APIError: LocalizedError {
    case httpError(Int, String?)
    case decodingFailed
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .httpError(let code, let msg):
            return msg ?? "Request failed (\(code))."
        case .decodingFailed:
            return "Unexpected server response."
        case .notAuthenticated:
            return "Session expired. Please log in again."
        }
    }
}

final class AuthService {
    static let shared = AuthService()
    private init() {}

    private let base = API.baseURL

    // MARK: - Auth

    func sendOTP(phone: String) async throws -> String? {
        struct Body: Encodable { let phone: String }
        struct OTPSentResponse: Decodable { let otp: String? }
        let data = try JSONEncoder().encode(Body(phone: phone))
        let response: OTPSentResponse = try await perform(
            path: API.Auth.sendOTP, method: "POST", bodyData: data, requiresAuth: false)
        return response.otp
    }

    func verifyOTP(phone: String, otp: String) async throws -> TokenResponse {
        struct Body: Encodable { let phone: String; let otp: String }
        let data = try JSONEncoder().encode(Body(phone: phone, otp: otp))
        return try await perform(path: API.Auth.verifyOTP, method: "POST",
                                 bodyData: data, requiresAuth: false)
    }

    func refreshTokens(refreshToken: String) async throws -> TokenResponse {
        struct Body: Encodable { let refresh_token: String }
        let data = try JSONEncoder().encode(Body(refresh_token: refreshToken))
        return try await perform(path: API.Auth.refresh, method: "POST",
                                 bodyData: data, requiresAuth: false)
    }

    // MARK: - Rider

    func getUser(userId: String) async throws -> UserResponse {
        return try await perform(path: API.Users.get(id: userId), method: "GET",
                                 bodyData: nil, requiresAuth: false)
    }

    func getProfile() async throws -> UserResponse {
        return try await perform(path: API.Rider.profile, method: "GET",
                                 bodyData: nil, requiresAuth: true)
    }

    func updateProfile(_ update: UserUpdate) async throws -> UserResponse {
        let data = try JSONEncoder().encode(update)
        return try await perform(path: API.Rider.profile, method: "PUT",
                                 bodyData: data, requiresAuth: true)
    }

    // MARK: - Private helpers

    private func perform<T: Decodable>(
        path: String,
        method: String,
        bodyData: Data?,
        requiresAuth: Bool
    ) async throws -> T {
        let req = try buildRequest(path: path, method: method, bodyData: bodyData, requiresAuth: requiresAuth)
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw APIError.decodingFailed }
        guard (200..<300).contains(http.statusCode) else {
            let msg = (try? JSONDecoder().decode(ServerErrorBody.self, from: data))?.detail
            throw APIError.httpError(http.statusCode, msg)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }

    private func buildRequest(
        path: String,
        method: String,
        bodyData: Data?,
        requiresAuth: Bool
    ) throws -> URLRequest {
        guard let url = URL(string: base + path) else {
            throw APIError.httpError(0, "Invalid URL")
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = bodyData
        if requiresAuth {
            guard let token = KeychainService.shared.get(.accessToken) else {
                throw APIError.notAuthenticated
            }
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return req
    }
}

private struct ServerErrorBody: Decodable {
    let detail: String?
}
