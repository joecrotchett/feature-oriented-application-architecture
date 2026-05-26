import XCTest

/// Smoke test verifying the app launches without crashing.
/// Catches composition-layer issues like Firebase misconfiguration,
/// missing plists, or dependency wiring failures that unit tests can't detect.
final class KLoveCloneUITests: XCTestCase {
    func testAppLaunches() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
    }
}
