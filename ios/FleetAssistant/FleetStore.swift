import SwiftUI

@MainActor
final class FleetStore: ObservableObject {
    enum State: Equatable {
        case loading, ready([Trip]), failed(String)
    }
    @Published private(set) var state: State = .loading
    private let repository: any TripRepository

    init(repository: any TripRepository = BundledTripRepository()) {
        self.repository = repository
    }

    func load() async {
        state = .loading
        do {
            let trips = try await repository.load()
            try Task.checkCancellation()
            state = .ready(trips)
        } catch is CancellationError {
            return
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
