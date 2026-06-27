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
        requiresAuth: Bool = true
    ) async throws -> T {
        let req = try buildRequest(urlString, method: method, body: body, requiresAuth: requiresAuth)
        let (data, response) = try await URLSession.shared.data(for: req)

        guard let http = response as? HTTPURLResponse else { throw APIError.decodingFailed }
        guard (200..<300).contains(http.statusCode) else {
            let message = (try? decoder.decode(ServerError.self, from: data))?.detail
            throw APIError.httpError(http.statusCode, message)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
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
