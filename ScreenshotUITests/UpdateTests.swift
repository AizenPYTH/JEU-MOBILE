import XCTest

/// The update of a real player, in two halves played by the `update` job of ios-build.yml (« [update] » in the
/// commit message): `testBeforeTheUpdate` plays in the version that is on the App Store, built from its own
/// commit; the new version is then installed over it, and `testAfterTheUpdate` looks for everything that was
/// there: the cases solved, the challenge of the day, the case left half-way, the story. Nothing is reset.
@MainActor
final class UpdateTests: XCTestCase {
    private var app: XCUIApplication!
    private let french = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReminders", "NO", "-UITestDay", "0"]

    override func setUp() async throws {
        continueAfterFailure = true
        app = XCUIApplication()
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func snap(_ name: String) {
        sleep(1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func see(_ id: String, _ timeout: TimeInterval = 10) {
        if !element(id).waitForExistence(timeout: timeout) { snap("manque-\(id)"); XCTFail("Missing: \(id)") }
    }

    private func tap(_ id: String) {
        see(id)
        for _ in 0..<12 where !element(id).isHittable { app.swipeUp(velocity: .slow) }
        element(id).coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        sleep(1)
    }

    func testBeforeTheUpdate() {
        app.launchArguments = french + ["-UITestReset", "YES", "-UITestFirstLaunch", "skip", "-UITestSolved", "case_001,case_002,case_003"]
        app.launch()
        see("mode.daily", 25)
        // The challenge of the day, second try.
        tap("mode.daily")
        tap("daily.open")
        for piece in ["a", "b"] { tap("daily.piece.\(piece)"); tap("daily.submit") }
        see("daily.explanation")
        snap("U1-defi")
        tap("daily.back")
        // The story, started.
        tap("mode.story")
        tap("story.open")
        tap("creator.template.vincent")
        tap("creator.next")
        see("creator.confirm")
        element("creator.confirm").press(forDuration: 2.2)
        see("story.scene", 15)
        sleep(2)
        app.terminate()
        // A case left half-way.
        app.launchArguments = french
        app.launch()
        see("mode.investigations", 25)
        tap("mode.investigations")
        // The next one to solve is the folder on the desk, not a row of the list.
        tap("home.start")
        tap("intro.start")
        see("phone.timer", 20)
        sleep(6)
        snap("U2-enquete-en-cours")
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.terminate()
        app.launch()
        see("home.resume", 25)
        snap("U3-bureau-avant")
        app.terminate()
    }

    func testAfterTheUpdate() {
        app.launchArguments = french + ["-UITestNews", "YES"]
        app.launch()
        see("news.view", 25)
        snap("V1-quoi-de-neuf")
        tap("news.close")
        see("home.resume")
        snap("V2-bureau-apres")
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '#004' OR label CONTAINS '004'")).firstMatch.exists,
                      "L'enquête commencée est toujours celle du Bureau")
        tap("home.resume")
        see("phone.timer", 20)
        snap("V3-enquete-reprise")
        app.terminate()

        app.launchArguments = french
        app.launch()
        see("mode.daily", 25)
        tap("mode.daily")
        snap("V4-defi")
        tap("daily.open")
        see("daily.explanation")
        snap("V5-defi-deja-joue")
        tap("daily.back")
        tap("mode.story")
        tap("story.open")
        see("story.hub", 12)
        snap("V6-histoire")
        XCTAssertFalse(element("creator.firstName").exists, "L'histoire commencée est gardée")
        app.terminate()

        app.launch()
        see("tab.investigator", 25)
        tap("tab.investigator")
        see("profile.view")
        snap("V7-enqueteur")
        for _ in 0..<12 where !(element("profile.stats").exists && element("profile.stats").isHittable) { app.swipeUp(velocity: .slow) }
        snap("V8-statistiques")
        for _ in 0..<12 where !(element("profile.history").exists && element("profile.history").isHittable) { app.swipeUp(velocity: .slow) }
        snap("V9-historique")
    }
}
