import XCTest

final class FleetAssistantUITests: XCTestCase {
    func testOpenTripAndConfigureHandoff() {
        let app = XCUIApplication()
        app.launch()
        // The fixture must load and expose the delayed trip in the native manifest.
        let trip = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "FL-2042")).firstMatch
        XCTAssertTrue(trip.waitForExistence(timeout: 15))
        trip.tap()
        XCTAssertTrue(app.navigationBars["FL-2042"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Latest checkpoint"].exists)
        XCTAssertTrue(app.staticTexts["Maple Airport"].exists)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Delayed trip detail"
        screenshot.lifetime = .keepAlways
        add(screenshot)
        // If the demo is not configured, settings offers the HTTPS field.
        let settings = app.buttons["Configure hosted demo URL"]
        if !settings.isHittable { app.swipeUp() }
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        XCTAssertTrue(app.navigationBars["Demo settings"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["https://your-demo.example"].exists)
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["FL-2042"].waitForExistence(timeout: 5))
    }
}
