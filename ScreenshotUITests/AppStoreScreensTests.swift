import XCTest

/// The App Store captures (6.9-inch iPhone), and the same screens on the smallest iPhone with large
/// text. Never a solution: only #001's file, everyday conversations and the empty side of the game.
/// Run by the `captures` job of ios-build.yml (commit message containing « [captures] »).
@MainActor
final class AppStoreScreensTests: XCTestCase {
    private var app: XCUIApplication!
    private var prefix = ""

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
        attachment.name = prefix + name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func tap(_ id: String) {
        let target = element(id)
        clearBanner()
        // A notification leaves by itself. An incoming call too, but it must never stop a touch: not waited for.
        for _ in 0..<10 where element("phone.banner").exists { sleep(1) }
        if element("phone.signal").exists && target.exists && !target.isHittable {
            target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            return
        }
        // Lists are lazy: a row further down does not exist until it is scrolled to.
        if !target.waitForExistence(timeout: 6) || !target.isHittable {
            for _ in 0..<10 where !(target.exists && target.isHittable) { app.swipeUp(velocity: .slow) }
        }
        // A row at the very bottom counts as reachable while its centre is under the bar of the investigation.
        let bar = element("phone.timer")
        if !id.hasPrefix("phone.") && bar.exists {
            for _ in 0..<3 where target.exists && target.frame.midY < bar.frame.minY + 40 && target.frame.midY > bar.frame.minY - 60 {
                app.swipeUp(velocity: .slow)
                sleep(1)
            }
        }
        XCTAssertTrue(target.exists, "Missing: \(id)")
        XCTAssertTrue(target.isHittable, "Hors écran : \(id)")
        // By its centre: XCUITest's own tap fails if a notification slides in at that very moment.
        target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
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
        let icon = element("app.\(id)")
        tap("app.\(id)")
        // A notification that slides under the finger opens its own conversation, as on any phone: back.
        // In #001 two of them come 25 s apart, the time of one try on a slow Mac: three tries.
        // Still on the home screen, the touch was lost: that is a defect of the game, and it fails.
        for attempt in 1...3 {
            if element("app.title").waitForExistence(timeout: 6) || icon.exists { break }
            snap("retry-notification-\(id)-\(attempt)")
            tap("phone.home")
            tap("app.\(id)")
        }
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

    func testAppStoreScreens() {
        // The store's pictures (big iPhone) show the real 08:00; elsewhere a slow Mac must not run out of time.
        if UIScreen.main.bounds.height < 700 { app.launchArguments += ["-UITestDuration", "1800"] }
        tour()
    }

    /// The same pictures for the English page. Every step is found by its identifier, not by its words.
    func testAppStoreScreensEnglish() {
        prefix = "EN-"
        app.launchArguments = app.launchArguments.map { ["(fr)": "(en)", "fr_FR": "en_US"][$0] ?? $0 }
        if UIScreen.main.bounds.height < 700 { app.launchArguments += ["-UITestDuration", "1800"] }
        tour()
    }

    /// Same tour with the largest usual text size: nothing out of reach.
    func testLargeText() {
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityM", "-UITestDuration", "1800"]
        tour()
    }

    // MARK: - The screens of the 1.1 on the same phones

    private func see(_ id: String, _ timeout: TimeInterval = 8) {
        XCTAssertTrue(element(id).waitForExistence(timeout: timeout), "Missing: \(id)")
    }

    /// The day's case (the keypad), the two phones of #006, a confrontation and what comes after.
    private func newScreens() {
        app.launchArguments += ["-UITestSolved", "case_001", "-UITestDay", "1"]
        app.launch()
        see("mode.alibi", 25)
        tap("mode.daily")
        see("daily.open")
        sleep(1)
        snap("N0-onglet-defi")
        tap("daily.open")
        see("daily.title")
        snap("N1-affaire-du-jour")
        for digit in "1946" { tap("daily.key.\(digit)") }
        snap("N2-code")
        tap("daily.submit")
        see("daily.explanation")
        snap("N3-explication")
        tap("daily.back")
        tap("mode.investigations")

        tap("case.case_006")
        see("intro.start")
        tap("intro.start")
        see("phone.timer", 15)
        see("phone.switch.dev_theo")
        snapCalm("N4-telephone-de-blanche")
        tap("phone.switch.dev_theo")
        sleep(1)
        XCTAssertTrue(element("phone.switch.dev_theo").isSelected, "Le téléphone de Théo en main")
        snap("N5-telephone-de-theo")
        // Large text on the small iPhone: the search stays reachable at the bottom of the home screen.
        app.swipeUp()
        snap("N5b-accueil-en-bas")
        app.swipeDown()
        openApp("phone")
        clearBanner()
        element("call.k_b_2151").press(forDuration: 1)
        see("filing.confirm")
        tap("filing.confirm")
        sleep(1)
        tap("phone.carnet")
        tap("notebook.accuse")
        if element("notebook.concludeAnyway").waitForExistence(timeout: 2) { element("notebook.concludeAnyway").tap() }
        // On the small iPhone the bar covers the centre of this card: touched where it shows, as a player does.
        let didier = element("accuse.suspect.s_didier")
        for _ in 0..<10 where !(didier.exists && didier.isHittable) { app.swipeUp(velocity: .slow) }
        didier.tap()
        XCTAssertTrue(didier.isSelected, "Le suspect n'est pas sélectionné")
        snap("N6-qui-est-responsable")
        element("accuse.hold").press(forDuration: 2.2)
        see("confront.view", 10)
        snap("N7-confrontation")
        tap("confront.continue")
        // One touch in seven runs was lost here on a slow Mac: a second one, and a picture that says so.
        if !element("confront.lay").waitForExistence(timeout: 8) {
            snap("retry-continuer")
            tap("confront.continue")
        }
        see("confront.lay")
        snap("N8-declaration")
        tap("confront.lay")
        see("confront.piece.call:k_b_2151")
        snap("N9-choisir-une-piece")
        tap("confront.piece.call:k_b_2151")
        see("confront.slip")
        snap("N10-reaction")
        for _ in 2...3 {
            tap("confront.continue")
            see("confront.pass")
            tap("confront.pass")
            see("confront.continue")
        }
        tap("confront.continue")
        see("confront.maintain")
        snap("N11-decision")
        tap("confront.maintain")
        see("result.read", 15)
        snap("N12-rapport")
        for _ in 0..<12 where !(element("result.epilogue").exists && element("result.epilogue").isHittable) { app.swipeUp(velocity: .slow) }
        see("result.epilogue")
        snap("N13-et-apres")
    }

    func testNewScreens() { newScreens() }

    func testNewScreensLargeText() {
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityM"]
        newScreens()
    }
}
