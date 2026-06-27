import Foundation

struct RideRecord: Identifiable {
    let id: String
    let date: Date
    let from: String
    let to: String
    let driverName: String
    let vehicleType: String
    let fareTotal: Int

    var formattedFare: String { return "₹\(fareTotal)" }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy, h:mm a"
        return f.string(from: date)
    }
}

extension RideRecord {
    static let samples: [RideRecord] = [
        RideRecord(
            id: "r1",
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
            from: "Gandhipuram Bus Stand",
            to: "Coimbatore Airport",
            driverName: "Raju Kumar",
            vehicleType: "Sedan",
            fareTotal: 220
        ),
        RideRecord(
            id: "r2",
            date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(),
            from: "RS Puram",
            to: "Tidel Park, Coimbatore",
            driverName: "Suresh Babu",
            vehicleType: "Car",
            fareTotal: 145
        ),
        RideRecord(
            id: "r3",
            date: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date(),
            from: "Ukkadam",
            to: "Peelamedu",
            driverName: "Karthik R",
            vehicleType: "Bike",
            fareTotal: 65
        ),
        RideRecord(
            id: "r4",
            date: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
            from: "Singanallur",
            to: "Hopes College",
            driverName: "Vijay S",
            vehicleType: "Car",
            fareTotal: 110
        ),
    ]
}
