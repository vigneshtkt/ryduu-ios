import Foundation

enum API {
    static let baseURL = "https://ryduu.com/api/users"

    enum Auth {
        static let sendOTP    = "/auth/send-otp"
        static let verifyOTP  = "/auth/verify-otp"
        static let refresh    = "/auth/refresh"
    }

    enum Rider {
        static let profile = "/riders/profile"
    }

    enum Users {
        static func get(id: String) -> String { "/users/\(id)" }
    }
}
