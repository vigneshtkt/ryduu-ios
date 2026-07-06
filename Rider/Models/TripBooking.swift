import Foundation

struct TripBookRequest: Encodable {
    let pickup: LocationPoint
    let drop: LocationPoint
    let vehicleId: String?
    let tip: Double

    enum CodingKeys: String, CodingKey {
        case pickup
        case drop
        case vehicleId = "vehicle_id"
        case tip
    }
}

struct TripResponse: Decodable {
    let tripId: String
    let riderId: String
    let driverId: String?
    let vehicleId: String?
    let status: String
    let pickupLat: Double
    let pickupLng: Double
    let dropLat: Double
    let dropLng: Double
    let fare: Double?

    enum CodingKeys: String, CodingKey {
        case tripId    = "trip_id"
        case riderId   = "rider_id"
        case driverId  = "driver_id"
        case vehicleId = "vehicle_id"
        case status
        case pickupLat = "pickup_lat"
        case pickupLng = "pickup_lng"
        case dropLat   = "drop_lat"
        case dropLng   = "drop_lng"
        case fare
    }
}

extension TripResponse {
    static let localMock = TripResponse(
        tripId: "trip_local_001",
        riderId: "rider_local",
        driverId: "driver_local",
        vehicleId: nil,
        status: "pending",
        pickupLat: 11.0168,
        pickupLng: 76.9558,
        dropLat: 11.0200,
        dropLng: 76.9600,
        fare: 45.0
    )
}
