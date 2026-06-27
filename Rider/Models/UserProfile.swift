import Foundation

struct TokenResponse: Decodable {
    let access_token: String
    let refresh_token: String
    let token_type: String
}

struct UserResponse: Decodable {
    let user_id: String
    let phone: String?
    let name: String?
    let email: String?
    let gender: String?
    let wallet_balance: Double
    let rating: Double
}

struct UserUpdate: Encodable {
    let name: String?
    let email: String?
    let gender: String?
    let profile_photo: String?
}
