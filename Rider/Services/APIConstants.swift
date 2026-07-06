import Foundation

enum API {
    private static let base = "https://ryduu.com/api"

    enum Auth {
        static let sendOTP   = base + "/users/auth/send-otp"
        static let verifyOTP = base + "/users/auth/verify-otp"
        static let refresh   = base + "/users/auth/refresh"
    }

    enum Rider {
        static let profile = base + "/users/riders/profile"
    }

    enum Users {
        static func get(id: String) -> String { base + "/users/users/\(id)" }
    }

    enum Trips {
        static let estimate      = base + "/trips/estimate"
        static let driversNearby = base + "/trips/drivers/nearby"
        static let book          = base + "/trips/book"
        static let vehiclesList  = base + "/trips/vehicles/services/list"
    }
}
