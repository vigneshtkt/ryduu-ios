import Foundation
import CoreLocation

// Fields the API provides (estimated_fare, eta_mins).
// distanceKm is calculated from pickup/drop CLLocationCoordinate2D — not from the API.

struct FareBreakdown: Codable {
    let vehicleId: String
    let estimatedFare: Double
    let distanceKm: Double
    let etaMins: Int

    var formattedFare: String     { "₹\(Int(estimatedFare))" }
    var formattedDistance: String { String(format: "%.1f km", distanceKm) }
    var formattedETA: String      { "\(etaMins) mins" }
}

extension FareBreakdown {
    // Local fallback — loaded from Rider/data/fares.json when USE_LOCAL_DATA=true.
    // distanceKm is 0 here; TripDataProvider overwrites it with the real geo distance.
    static let all: [FareBreakdown] = {
        guard let url = Bundle.main.url(forResource: "fares", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let fares = try? JSONDecoder().decode([FareBreakdown].self, from: data)
        else { return [] }
        return fares
    }()

    static func local(for vehicleId: String) -> FareBreakdown? {
        all.first { $0.vehicleId == vehicleId }
    }

    func withDistance(_ km: Double) -> FareBreakdown {
        FareBreakdown(vehicleId: vehicleId, estimatedFare: estimatedFare,
                      distanceKm: km, etaMins: etaMins)
    }
}
