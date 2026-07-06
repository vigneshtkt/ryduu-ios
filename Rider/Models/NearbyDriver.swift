import Foundation

struct NearbyDriversResponse: Decodable {
    let userLat: Double
    let userLng: Double
    let radiusKm: Double
    let totalDrivers: Int
    let drivers: [NearbyDriverInfo]

    enum CodingKeys: String, CodingKey {
        case userLat      = "user_lat"
        case userLng      = "user_lng"
        case radiusKm     = "radius_km"
        case totalDrivers = "total_drivers"
        case drivers
    }
}

struct NearbyDriverInfo: Decodable {
    let driverId: String
    let lat: Double
    let lng: Double
    let distanceKm: Double
    let vehicleType: String
    let vehicleModel: String
    let vehicleColor: String
    let regNumber: String
    let rating: Double
    let isFemale: Bool

    enum CodingKeys: String, CodingKey {
        case driverId     = "driver_id"
        case lat, lng
        case distanceKm   = "distance_km"
        case vehicleType  = "vehicle_type"
        case vehicleModel = "vehicle_model"
        case vehicleColor = "vehicle_color"
        case regNumber    = "reg_number"
        case rating
        case isFemale     = "is_female"
    }
}

extension NearbyDriverInfo {
    // Simulated drivers around Coimbatore city centre (11.0168, 76.9558)
    static let localMock: [NearbyDriverInfo] = [
        NearbyDriverInfo(driverId: "d1", lat: 11.0185, lng: 76.9571, distanceKm: 0.3,
                         vehicleType: "bike",    vehicleModel: "Bajaj Pulsar", vehicleColor: "Black",  regNumber: "TN37AA1234", rating: 4.8, isFemale: false),
        NearbyDriverInfo(driverId: "d2", lat: 11.0152, lng: 76.9540, distanceKm: 0.4,
                         vehicleType: "auto",    vehicleModel: "Bajaj RE",     vehicleColor: "Yellow", regNumber: "TN37BB5678", rating: 4.6, isFemale: false),
        NearbyDriverInfo(driverId: "d3", lat: 11.0200, lng: 76.9610, distanceKm: 0.6,
                         vehicleType: "cab",     vehicleModel: "Maruti Swift", vehicleColor: "White",  regNumber: "TN37CC9012", rating: 4.9, isFemale: false),
        NearbyDriverInfo(driverId: "d4", lat: 11.0140, lng: 76.9580, distanceKm: 0.5,
                         vehicleType: "bike",    vehicleModel: "Honda Activa", vehicleColor: "Blue",   regNumber: "TN37DD3456", rating: 4.7, isFemale: true),
        NearbyDriverInfo(driverId: "d5", lat: 11.0175, lng: 76.9525, distanceKm: 0.7,
                         vehicleType: "scooter", vehicleModel: "TVS Jupiter",  vehicleColor: "Red",    regNumber: "TN37EE7890", rating: 4.5, isFemale: false),
        NearbyDriverInfo(driverId: "d6", lat: 11.0220, lng: 76.9560, distanceKm: 0.8,
                         vehicleType: "auto",    vehicleModel: "Piaggio Ape",  vehicleColor: "Green",  regNumber: "TN37FF2345", rating: 4.3, isFemale: false),
    ]
}
