import Foundation

// MARK: - Errors

enum APIError: LocalizedError {
    case httpError(Int, String?)
    case decodingFailed
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .httpError(let code, let msg): return msg ?? "Request failed (\(code))."
        case .decodingFailed:              return "Unexpected server response."
        case .notAuthenticated:            return "Session expired. Please log in again."
        }
    }
}

extension Notification.Name {
    static let sessionExpired = Notification.Name("com.ryduu.sessionExpired")
}

// MARK: - Client

final class APIClient {
    static let shared = APIClient()
    private init() {}

    private let decoder = JSONDecoder()

    /// Executes an HTTP request and decodes the response into `T`.
    /// Bearer token is injected automatically when `requiresAuth` is true.
    func request<T: Decodable>(
        _ urlString: String,
        method: String = "GET",
        body: Data? = nil,
        requiresAuth: Bool = true,
        isRetry: Bool = false
    ) async throws -> T {
        let sep = String(repeating: "-", count: 50)
        print("\n\(sep) REQUEST \(sep)")
        print("[\(method)] \(urlString)")
        if let body, let payload = String(data: body, encoding: .utf8) {
            print("Body:\n\(payload)")
        }
        print(sep)

        let req = try buildRequest(urlString, method: method, body: body, requiresAuth: requiresAuth)
        let (data, response) = try await URLSession.shared.data(for: req)

        guard let http = response as? HTTPURLResponse else { throw APIError.decodingFailed }

        let responseString = String(data: data, encoding: .utf8) ?? "<unreadable>"
        print("\n\(sep) RESPONSE \(sep)")
        print("Status: \(http.statusCode)")
        print("Body:\n\(responseString)")
        print(sep)

        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401, requiresAuth, !isRetry {
                print("[APIClient] 401 — attempting token refresh")
                if let retried: T = try? await refreshAndRetry(urlString, method: method, body: body) {
                    return retried
                }
                print("[APIClient] Refresh failed — logging out")
                KeychainService.shared.clearAll()
                NotificationCenter.default.post(name: .sessionExpired, object: nil)
                throw APIError.notAuthenticated
            }
            let message = (try? decoder.decode(ServerError.self, from: data))?.detail
            throw APIError.httpError(http.statusCode, message)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }

    private func refreshAndRetry<T: Decodable>(
        _ urlString: String,
        method: String,
        body: Data?
    ) async throws -> T {
        guard let refreshToken = KeychainService.shared.get(.refreshToken) else {
            throw APIError.notAuthenticated
        }
        let refreshBody = try JSONEncoder().encode(RefreshBody(refresh_token: refreshToken))
        let tokens: RefreshResponse = try await request(
            API.Auth.refresh, method: "POST", body: refreshBody, requiresAuth: false, isRetry: true
        )
        print("[APIClient] Token refreshed — new access_token: \(tokens.access_token)")
        KeychainService.shared.save(tokens.access_token, forKey: .accessToken)
        KeychainService.shared.save(tokens.refresh_token, forKey: .refreshToken)

        return try await request(urlString, method: method, body: body, requiresAuth: true, isRetry: true)
    }

    // MARK: - Private

    private func buildRequest(
        _ urlString: String,
        method: String,
        body: Data?,
        requiresAuth: Bool
    ) throws -> URLRequest {
        guard let url = URL(string: urlString) else {
            throw APIError.httpError(0, "Invalid URL")
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = body

        if requiresAuth {
            guard let token = KeychainService.shared.get(.accessToken) else {
                throw APIError.notAuthenticated
            }
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return req
    }
}

private struct ServerError: Decodable {
    let detail: String?
}

private struct RefreshBody: Encodable {
    let refresh_token: String
}

private struct RefreshResponse: Decodable {
    let access_token: String
    let refresh_token: String
}
