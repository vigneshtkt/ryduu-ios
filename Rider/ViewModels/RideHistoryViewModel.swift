import Foundation
import Combine

@MainActor
final class RideHistoryViewModel: ObservableObject {
    @Published var rides: [RideRecord] = RideRecord.samples
    @Published var isLoading: Bool = false

    func load() async {
        // Future: fetch from API
    }
}
