import Foundation

final class TripEstimateService {
    static let shared = TripEstimateService()
    private init() {}

    private let client = APIClient.shared
    private let encoder = JSONEncoder()

    func estimate(
        vehicleType: String,
        pickup: LocationPoint,
        drop: LocationPoint
    ) async throws -> TripEstimateResponse {
        let body = try encoder.encode(TripEstimateRequest(vehicleType: vehicleType, pickup: pickup, drop: drop))
        return try await client.request(API.Trips.estimate, method: "POST", body: body)
    }
}
