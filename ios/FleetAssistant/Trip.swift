import Foundation

struct Trip: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let origin: String
    let destination: String
    let status: String
    let etaMinutes: Int
    let distanceKm: Double
    let note: String

    var etaText: String { etaMinutes == 0 ? "Arrived" : "\(etaMinutes) min" }
}

enum TripLoadError: LocalizedError {
    case missingFixture
    var errorDescription: String? { "The bundled demo trip data is missing." }
}

protocol TripRepository: Sendable {
    func load() async throws -> [Trip]
}

struct BundledTripRepository: TripRepository {
    func load() async throws -> [Trip] {
        guard let url = Bundle.main.url(forResource: "trips", withExtension: "json") else {
            throw TripLoadError.missingFixture
        }
        return try JSONDecoder().decode([Trip].self, from: Data(contentsOf: url))
    }
}

enum DemoLink {
    static func make(base: String, tripID: String) -> URL? {
        guard var parts = URLComponents(string: base.trimmingCharacters(in: .whitespacesAndNewlines)),
              parts.scheme?.lowercased() == "https",
              let host = parts.host, !host.isEmpty,
              parts.user == nil, parts.password == nil else { return nil }

        var items = parts.queryItems ?? []
        items.removeAll { $0.name == "trip" }
        items.append(URLQueryItem(name: "trip", value: tripID))
        parts.queryItems = items
        parts.fragment = nil
        return parts.url
    }
}
