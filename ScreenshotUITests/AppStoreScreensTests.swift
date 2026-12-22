import XCTest

/// The App Store captures (6.9-inch iPhone), and the same screens on the smallest iPhone with large
/// text. Never a solution: only #001's file, everyday conversations and the empty side of the game.
/// Run by the `captures` job of ios-build.yml (commit message containing « [captures] »).
@MainActor
final class AppStoreScreensTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReset", "YES",
                               "-UITestFirstLaunch", "skip"]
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

    private func tap(_ id: String) {
        let target = element(id)
        XCTAssertTrue(target.waitForExistence(timeout: 12), "Missing: \(id)")
        for _ in 0..<10 where !target.isHittable { app.swipeUp(velocity: .slow) }
        XCTAssertTrue(target.isHittable, "Hors écran : \(id)")
        target.tap()
    }

    private func openApp(_ id: String) {
        tap("phone.home")
        tap("app.\(id)")
        XCTAssertTrue(element("app.title").waitForExistence(timeout: 6), "Missing: \(id)")
    }

    private func tour() {
        app.launch()
        XCTAssertTrue(element("case.case_002").waitForExistence(timeout: 25), "Missing: Bureau")
        snap("1-bureau")
        tap("mode.alibi")
        snap("7-alibi")
        tap("mode.investigations")
        // The folder on the desk (#001).
        tap("home.start")
        XCTAssertTrue(element("intro.start").waitForExistence(timeout: 8), "Missing: dossier")
        snap("2-dossier")
        tap("intro.start")
        XCTAssertTrue(element("phone.timer").waitForExistence(timeout: 15), "Missing: téléphone")
        snap("3-telephone")
        openApp("messages")
        snap("4-messages")
        tap("conversation.c_group")
        snap("4b-conversation")
        openApp("photos")
        snap("5-photos")
        tap("photo.p_b07")
        snap("5b-photo")
        openApp("messages")
        tap("conversation.c_maman")
        let message = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "message.")).allElementsBoundByIndex.last { $0.isHittable }
        message?.press(forDuration: 1)
        snap("6a-versement")
        if element("filing.confirm").waitForExistence(timeout: 3) { element("filing.confirm").tap() }
        sleep(1)
        tap("phone.carnet")
        XCTAssertTrue(element("notebook.title").waitForExistence(timeout: 6), "Missing: Carnet")
        snap("6-carnet")
        tap("notebook.tab.suspects")
        snap("6b-suspects")
    }

    func testAppStoreScreens() { tour() }

    /// Same tour with the largest usual text size: nothing out of reach.
    func testLargeText() {
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityM"]
        tour()
    }
}
