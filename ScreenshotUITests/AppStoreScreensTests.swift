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
        clearBanner()
        // Lists are lazy: a row further down does not exist until it is scrolled to.
        if !target.waitForExistence(timeout: 6) || !target.isHittable {
            for _ in 0..<10 where !(target.exists && target.isHittable) { app.swipeUp(velocity: .slow) }
        }
        XCTAssertTrue(target.exists, "Missing: \(id)")
        XCTAssertTrue(target.isHittable, "Hors écran : \(id)")
        target.tap()
    }

    /// A live notification would cover the capture.
    private func clearBanner() {
        let banner = app.buttons["banner.open"]
        if banner.exists {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75)).tap()
            _ = banner.waitForNonExistence(timeout: 6)
        }
    }

    /// Once the time penalty and any notification are gone.
    private func snapCalm(_ name: String) {
        sleep(3)
        for _ in 0..<8 where element("phone.banner").exists { sleep(1) }
        snap(name)
    }

    /// Long press on a message: it goes into the file, the slip is on screen.
    private func fileMessage(_ conversation: String, _ message: String) {
        openApp("messages")
        tap("conversation.\(conversation)")
        let bubble = element("message.\(message)")
        if !bubble.waitForExistence(timeout: 5) {
            // A message arriving at that very moment moves its conversation to the top of the list.
            snap("retry-ouvrir-\(conversation)")
            openApp("messages")
            tap("conversation.\(conversation)")
        }
        XCTAssertTrue(bubble.waitForExistence(timeout: 6), "Missing: \(message)")
        // The conversation settles first; a live notification can still take the press.
        sleep(1)
        clearBanner()
        bringBelowHeader(bubble)
        bubble.press(forDuration: 1)
        if !element("filing.confirm").waitForExistence(timeout: 4) {
            snap("retry-\(message)")
            clearBanner()
            bringBelowHeader(bubble)
            bubble.press(forDuration: 1)
        }
        XCTAssertTrue(element("filing.confirm").waitForExistence(timeout: 5), "Missing: fiche")
    }

    /// A message that has just arrived pushes the others up: the bubble may be under the header.
    private func bringBelowHeader(_ bubble: XCUIElement) {
        for _ in 0..<4 where bubble.exists && bubble.frame.minY < 130 {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.4))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.6)))
        }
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
        snapCalm("4b-conversation")
        openApp("photos")
        // Past the evening of the case: the gallery is shot on its everyday pictures.
        app.swipeUp()
        snapCalm("5-photos")
        tap("photo.p_b07")
        snapCalm("5b-photo")
        fileMessage("c_karim", "m_c_karim_010")
        snapCalm("6a-versement")
        element("filing.confirm").tap()
        fileMessage("c_group", "m_c_group_037")
        element("filing.confirm").tap()
        fileMessage("c_lucas", "m_c_lucas_025")
        element("filing.confirm").tap()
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
