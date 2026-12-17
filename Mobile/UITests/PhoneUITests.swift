import XCTest

final class PhoneUITests: XCTestCase {
    @MainActor
    func testShell() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing"]

        func tap(_ id: String) {
            let item = app.buttons[id]
            let ready = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "exists == true AND hittable == true"), object: item)
            XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 8), .completed, id)
            item.tap()
        }
        func shot(_ name: String) {
            let attachment = XCTAttachment(screenshot: app.screenshot())
            attachment.name = name
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        app.launch()
        XCTAssertTrue(app.buttons["unlock"].waitForExistence(timeout: 10))
        shot("Lock")
        tap("unlock")
        XCTAssertTrue(app.buttons["tool-Calcul"].waitForExistence(timeout: 5))
        shot("Desktop")
        tap("tool-Calcul")
        for key in [2, 12, 3, 11] { tap("key-\(key)") }
        XCTAssertEqual(app.staticTexts["result"].label, "5")
        shot("Calculator")
        tap("home")
        tap("tool-Notes")
        tap("new-entry")
        let title = app.textFields["title"]
        XCTAssertTrue(title.waitForExistence(timeout: 4))
        title.tap()
        let unique = "Journal " + String(UUID().uuidString.prefix(6))
        title.typeText(unique)
        tap("save-entry")
        app.terminate()
        app.launch()
        tap("unlock")
        tap("tool-Notes")
        XCTAssertTrue(app.buttons[unique].waitForExistence(timeout: 6))
        tap("home")
        tap("controls")
        XCTAssertTrue(app.sliders.firstMatch.waitForExistence(timeout: 4))
        tap("Fermer")
        XCTAssertTrue(app.sliders.firstMatch.waitForNonExistence(timeout: 4))
        tap("lock")
        XCTAssertTrue(app.buttons["unlock"].waitForExistence(timeout: 4))
        tap("unlock")
        XCTAssertTrue(app.buttons["tool-Calendrier"].waitForExistence(timeout: 4))
        for name in [
            "Calendrier", "Horloge", "Photos", "Appareil", "Rappels", "Fichiers", "Contacts",
            "Console", "Réglages", "Téléphone", "Web", "Messages", "Musique", "Croquis",
        ] {
            tap("tool-" + name)
            XCTAssertTrue(app.buttons["home"].exists || app.buttons["home"].waitForExistence(timeout: 4))
            if name == "Réglages" { shot("Settings") }
            if name == "Console" {
                XCTAssertTrue(app.staticTexts["kernelXNU"].waitForExistence(timeout: 5))
                shot("Diagnostics")
            }
            tap("home")
        }
    }
}
