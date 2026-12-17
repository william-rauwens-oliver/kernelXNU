import XCTest

final class PhoneUITests: XCTestCase {
    @MainActor
    func testPhone() {
        let app = XCUIApplication()
        app.launch()
        let screen = app.otherElements["phone"]
        XCTAssertTrue(screen.waitForExistence(timeout: 8))

        func tap(_ x: CGFloat, _ y: CGFloat, _ expected: String) {
            app.coordinate(withNormalizedOffset: CGVector(dx: x/402, dy: y/874)).tap()
            XCTAssertEqual(screen.value as? String, expected)
        }
        tap(155, 640, "Calcul 0")
        tap(157, 552, "Calcul 2")
        tap(333, 648, "Calcul 2")
        tap(245, 552, "Calcul 3")
        tap(245, 648, "Calcul 5")
        tap(201, 785, "Accueil 1")
        tap(247, 640, "Thèmes")
        tap(201, 420, "Thèmes")
        tap(201, 785, "Accueil 2")
        tap(201, 785, "Veille")
        tap(201, 416, "Accueil 2")
    }
}
