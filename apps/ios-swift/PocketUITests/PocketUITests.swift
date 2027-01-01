import XCTest

/// Drives the app on a simulator and keeps screenshots. Behaviour only: never report timings from here.
@MainActor
final class PocketUITests: XCTestCase {
    func testAddDeleteAndStress() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let total = app.staticTexts["total"]
        XCTAssertTrue(total.waitForExistence(timeout: 30))
        sleep(1)
        let before = cents(total.label)
        shot("1-list")

        app.buttons["add"].tap()
        XCTAssertTrue(app.buttons["save"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["save"].isEnabled)
        for key in ["1", "2", "5"] { app.buttons["key-\(key)"].tap() }
        XCTAssertEqual(app.staticTexts["amount"].label, "$1.25")
        sleep(1)
        shot("2-add-sheet")
        app.buttons["save"].tap()
        sleep(1)
        XCTAssertEqual(cents(total.label), before + 125)

        // The new entry has the highest id: 1001 after a fresh seed.
        let row = app.descendants(matching: .any)["row-1001"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))

        // A short swipe springs back.
        drag(row, to: 0.75)
        sleep(1)
        XCTAssertTrue(row.exists)

        // A long one deletes.
        drag(row, to: 0.15)
        sleep(2)
        XCTAssertFalse(row.exists)
        XCTAssertEqual(cents(total.label), before)

        // Scrolling still works with the swipe gesture on every row.
        app.swipeUp()
        app.swipeUp()
        shot("3-scrolled")
        // The lazy list drops the header once it is off screen.
        let title = app.staticTexts["title"]
        XCTAssertFalse(title.exists && title.isHittable)
        app.swipeDown(velocity: .fast)
        app.swipeDown(velocity: .fast)
        app.swipeDown(velocity: .fast)

        app.staticTexts["title"].press(forDuration: 1.2)
        sleep(2)
        shot("4-stress-10000")
    }

    private func drag(_ element: XCUIElement, to x: CGFloat) {
        let start = element.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
        let end = element.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func cents(_ label: String) -> Int {
        Int(label.filter(\.isNumber)) ?? -1
    }

    private func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
