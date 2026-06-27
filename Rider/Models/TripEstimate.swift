import Foundation

struct LocationPoint: Codable {
    let lat: Double
    let lng: Double
    let address: String?
}

struct TripEstimateRequest: Codable {
    let vehicleType: String
    let pickup: LocationPoint
    let drop: LocationPoint

    enum CodingKeys: String, CodingKey {
        case vehicleType = "vehicle_type"
        case pickup, drop
    }
}

struct TripEstimateResponse: Codable {
    let vehicleType: String
    let estimatedFare: Double
    let etaMins: Int

    enum CodingKeys: String, CodingKey {
        case vehicleType   = "vehicle_type"
        case estimatedFare = "estimated_fare"
        case etaMins       = "eta_mins"
    }
}
