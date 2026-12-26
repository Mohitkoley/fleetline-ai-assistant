import XCTest
@testable import FleetAssistant

final class TripTests: XCTestCase {
    func testDeepLinkRetainsOtherQueryItems() throws {
        let url = DemoLink.make(base: "https://demo.example/fleet?source=ios&trip=FL-2041", tripID: "FL-2042")
        let items = URLComponents(url: try XCTUnwrap(url), resolvingAgainstBaseURL: false)?.queryItems
        XCTAssertEqual(items?.filter { $0.name == "trip" }.map(\.value), ["FL-2042"])
        XCTAssertEqual(items?.first { $0.name == "source" }?.value, "ios")
    }
    func testRejectsInsecureAndCredentialBearingURLs() {
        XCTAssertNil(DemoLink.make(base: "http://demo.example", tripID: "FL-2041"))
        XCTAssertNil(DemoLink.make(base: "https://name:password@demo.example", tripID: "FL-2041"))
        XCTAssertNil(DemoLink.make(base: "not a URL", tripID: "FL-2041"))
    }
    func testBundledTripSnapshot() async throws {
        let trips = try await BundledTripRepository().load()
        XCTAssertEqual(trips.count, 3)
        XCTAssertEqual(trips.first { $0.id == "FL-2042" }?.etaMinutes, 35)
    }
}
