import Foundation
import MapKit
import Combine

@MainActor
final class DestinationSearchViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var suggestions: [MKLocalSearchCompletion] = []
    @Published var isResolving: Bool = false

    private let completer = MKLocalSearchCompleter()
    private var completerDelegate: CompleterDelegate?

    init() {
        let delegate = CompleterDelegate { [weak self] results in
            self?.suggestions = results
        }
        completerDelegate = delegate
        completer.delegate = delegate
        completer.resultTypes = [.pointOfInterest, .address]
    }

    func updateQuery() {
        if searchText.isEmpty {
            suggestions = []
        } else {
            completer.queryFragment = searchText
        }
    }

    func resolve(_ completion: MKLocalSearchCompletion) async -> MKMapItem? {
        isResolving = true
        defer { isResolving = false }
        let request = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: request)
        let response = try? await search.start()
        return response?.mapItems.first
    }
}

// MARK: - Completer delegate (NSObject bridge)

private final class CompleterDelegate: NSObject, MKLocalSearchCompleterDelegate {
    private let onUpdate: ([MKLocalSearchCompletion]) -> Void

    init(onUpdate: @escaping ([MKLocalSearchCompletion]) -> Void) {
        self.onUpdate = onUpdate
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        onUpdate(completer.results)
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        onUpdate([])
    }
}
