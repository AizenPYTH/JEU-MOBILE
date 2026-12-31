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
        // On iOS 17, Apple's test library inside the app stops it when the system's log overflows
        // (XCTAutomationSupport, runtime_issue_os_log_fault_callback): no system log there.
        if #unavailable(iOS 18.0) { app.launchEnvironment["OS_ACTIVITY_MODE"] = "disable" }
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
        audit(prefix + name)
    }

    /// What a picture does not say: a text or a button cut by an edge of the screen, or under the bottom
    /// edge of a page that does not scroll. The place of everything on screen is read and measured.
    private func audit(_ name: String) {
        guard let root = try? app.snapshot() else { return }
        var screen = root.frame
        if let i = app.launchArguments.firstIndex(of: "-UITestWindow") {
            let size = app.launchArguments[i + 1].split(separator: "x").compactMap { Double($0) }
            screen = CGRect(x: 0, y: 0, width: size[0], height: size[1])
        }
        var problems: [String] = []
        func visit(_ node: any XCUIElementSnapshot, scrolls: Int, sideways: Bool) {
            let f = node.frame
            if [.statusBar, .keyboard, .map].contains(node.elementType) { return }
            var (scrolls, sideways) = (scrolls, sideways)
            if [.scrollView, .table, .collectionView].contains(node.elementType) {
                scrolls += 1
                // A strip of chips scrolls sideways: its last ones are cut on purpose.
                if f.height < 200 { sideways = true }
            }
            let speaks = [.staticText, .button, .textField, .switch].contains(node.elementType) && !node.label.isEmpty
            if speaks, f.width > 6, f.height > 6, f.intersects(screen) {
                let what = "\(node.identifier.isEmpty ? String(node.label.prefix(40)) : node.identifier) \(Int(f.minX)),\(Int(f.minY)) \(Int(f.width))×\(Int(f.height))"
                if !sideways, f.minX < screen.minX - 2 || f.maxX > screen.maxX + 2 { problems.append("largeur " + what) }
                if scrolls == 0, f.maxY > screen.maxY + 2 || f.minY < screen.minY - 2 { problems.append("hauteur " + what) }
            }
            for child in node.children { visit(child, scrolls: scrolls, sideways: sideways) }
        }
        visit(root, scrolls: 0, sideways: false)
        if !problems.isEmpty { XCTFail("Hors cadre « \(name) » : \(Array(Set(problems)).sorted().prefix(6).joined(separator: " · "))") }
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
        _ = target.waitForExistence(timeout: 6)
        // A page that is still sliding in: a moment before scrolling.
        for _ in 0..<3 where target.exists && !target.isHittable { sleep(1) }
        if !target.exists || !target.isHittable {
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
        // The same under the button that holds the conclusion.
        let hold = element("accuse.hold")
        if !id.hasPrefix("accuse.hold"), !id.hasPrefix("accuse.back"), hold.exists {
            for _ in 0..<4 where target.exists && target.frame.midY > hold.frame.minY - 12 { app.swipeUp(velocity: .slow) }
        }
        // The same under the Bureau's tabs.
        let tabs = element("tab.bureau")
        if !id.hasPrefix("tab."), tabs.exists {
            for _ in 0..<4 where target.exists && target.frame.midY > tabs.frame.minY - 12 { app.swipeUp(velocity: .slow) }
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
        for attempt in 1...3 where !bubble.waitForExistence(timeout: 5) {
            // A message arriving at that very moment moves its conversation to the top of the list.
            snap("retry-ouvrir-\(conversation)-\(attempt)")
            for _ in 0..<12 where element("phone.banner").exists { sleep(1) }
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
        // A slip that is still closing takes the touch.
        sleep(1)
        tap("phone.home")
        let icon = element("app.\(id)")
        if !icon.waitForExistence(timeout: 4), element("phone.home").exists { tap("phone.home") }
        tap("app.\(id)")
        // A notification that slides under the finger opens its own conversation, as on any phone: back.
        // In #001 two of them come 25 s apart, the time of one try on a slow Mac: three tries.
        // Still on the home screen, the touch was lost: that is a defect of the game, and it fails.
        for attempt in 1...3 {
            if element("app.title").waitForExistence(timeout: 6) || icon.exists { break }
            snap("retry-notification-\(id)-\(attempt)")
            for _ in 0..<12 where element("phone.banner").exists { sleep(1) }
            tap("phone.home")
            for _ in 0..<12 where !icon.isHittable { sleep(1) }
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

    /// The pictures of the store's page that the 2.0 adds: a player in the middle of a career, no solution in sight.
    private func storeExtras() {
        app.launchArguments += ["-UITestSolved", "case_001,case_002,case_003,case_004,case_005,case_006", "-UITestSearches", "7", "-UITestDay", "7"]
        app.launch()
        see("home.duty", 25)
        snap("S1-bureau")
        tap("mode.search")
        see("search.start")
        tap("search.start")
        see("search.name")
        sleep(1)
        snap("S2-disparus")
        tap("search.back")
        tap("tab.investigator")
        see("profile.view")
        snap("S3-enqueteur")
        app.swipeUp(velocity: .slow)
        sleep(1)
        snap("S4-distinctions")
        app.terminate()
    }

    func testStoreExtras() {
        storeExtras()
        prefix = "EN-"
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-UITestReset", "YES", "-UITestFirstLaunch", "skip", "-UITestReminders", "NO"]
        storeExtras()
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

    // MARK: - Every other page of the 2.0

    /// Down a page, one picture per screen, until it stops moving.
    private func pages(_ name: String, _ count: Int) {
        for n in 1...count {
            snap("\(name)-\(n)")
            if n < count { app.swipeUp(velocity: .slow) }
        }
        for _ in 1..<count { app.swipeDown(velocity: .fast) }
    }

    private func everyScreen() {
        app.launchArguments += ["-UITestSolved", "case_001,case_002,case_003,case_004,case_005,case_006", "-UITestSearches", "5", "-UITestDay", "7"]
        app.launch()
        see("home.duty", 25)
        pages("E01-bureau", 5)
        tap("home.news")
        see("news.view")
        pages("E02-quoi-de-neuf", 3)
        // Pulled down from its top, the page has already closed, as any sheet.
        if element("news.close").waitForExistence(timeout: 2) { tap("news.close") }
        XCTAssertTrue(element("news.close").waitForNonExistence(timeout: 6), "« Au travail » ne ferme pas la page")
        for _ in 0..<5 { app.swipeDown(velocity: .fast) }

        tap("mode.search")
        see("search.start")
        pages("E03-disparus", 3)
        tap("search.start")
        see("search.name")
        pages("E04-avis", 3)
        let place = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'search.place.'")).firstMatch
        for _ in 0..<4 { app.swipeDown(velocity: .fast) }
        for _ in 0..<6 where !place.isHittable || place.frame.midY > app.frame.maxY * 0.85 { app.swipeUp(velocity: .slow) }
        place.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        see("search.placeNote")
        snap("E05-un-lieu")
        tap("search.send")
        see("search.confirm")
        snap("E06-envoyer")
        tap("search.confirm")
        sleep(1)
        snap("E07-apres-envoi")
        tap("search.back")
        see("search.start")
        let express = element("search.express")
        for _ in 0..<8 where express.frame.maxY > app.frame.maxY * 0.82 { app.swipeUp(velocity: .slow) }
        tap("search.express")
        see("express.start")
        snap("E08-alerte-regles")
        tap("express.start")
        see("express.round")
        pages("E09-alerte", 2)
        tap("express.back")
        see("mode.search")

        for _ in 0..<5 { app.swipeDown(velocity: .fast) }
        tap("mode.daily")
        see("daily.open")
        pages("E10-defi", 3)
        tap("daily.open")
        see("daily.title")
        pages("E11-affaire-du-jour", 2)
        tap("daily.back")
        see("mode.alibi")
        tap("mode.alibi")
        see("alibi.title")
        pages("E12-alibi", 3)
        tap("alibi.start")
        see("alibi.claim")
        pages("E13-alibi-dossier", 2)
        tap("alibi.briefingStart")
        see("phone.timer", 15)
        tap("phone.carnet")
        see("notebook.goal")
        snap("E14-alibi-carnet")
        tap("notebook.accuse")
        if element("notebook.concludeAnyway").waitForExistence(timeout: 2) { snap("E15-conclure-quand-meme"); tap("notebook.concludeAnyway") }
        see("alibi.question")
        pages("E16-alibi-verdict", 2)
        tap("alibi.answer.contradicted")
        sleep(1)
        // The same second try as in MainFlowTests: a slow Mac can let go too early.
        for _ in 0..<3 where !element("result.read").exists {
            if element("accuse.hold").exists { element("accuse.hold").press(forDuration: 2.6) }
            if element("result.read").waitForExistence(timeout: 8) { break }
            snap("retry-maintenir")
        }
        see("result.read", 15)
        tap("result.read")
        sleep(3)
        pages("E17-alibi-rapport", 4)
        for _ in 0..<12 where !(element("result.file").exists && element("result.file").isHittable) { app.swipeUp(velocity: .slow) }
        tap("result.file")
        see("alibi.title", 10)

        tap("tab.investigator")
        see("profile.view")
        pages("E18-enqueteur", 6)
        for _ in 0..<12 where !(element("profile.allDistinctions").exists && element("profile.allDistinctions").isHittable) { app.swipeUp(velocity: .slow) }
        tap("profile.allDistinctions")
        sleep(1)
        pages("E19-distinctions", 3)
        app.terminate()
    }

    /// The settings, the choice of the investigator, the story: from a second launch.
    private func otherScreens() {
        app.launch()
        see("tab.investigator", 25)
        tap("tab.investigator")
        see("profile.view")
        tap("profile.changeIdentity")
        see("who.continue")
        pages("E20-qui-enquete", 2)
        tap("who.continue")
        see("tab.investigator")
        tap("tab.investigator")
        for _ in 0..<12 where !(element("menu.settings").exists && element("menu.settings").isHittable) { app.swipeUp(velocity: .slow) }
        tap("menu.settings")
        see("settings.reminders")
        pages("E21-parametres", 4)
        app.terminate()

        app.launch()
        see("mode.story", 25)
        tap("mode.story")
        see("story.open")
        snap("E22-histoire")
        tap("story.open")
        see("creator.firstName")
        pages("E23-creation", 2)
        tap("creator.template.vincent")
        tap("creator.next")
        see("creator.confirm")
        pages("E24-dossier-enqueteur", 2)
        element("creator.confirm").press(forDuration: 2.2)
        see("story.scene", 15)
        sleep(2)
        snap("E25-scene")
        app.terminate()

        // A new case, a report with its long epilogue: the time runs out by itself.
        app.launchArguments += ["-UITestDuration", "20"]
        app.launch()
        see("mode.investigations", 25)
        tap("case.case_024")
        see("intro.start")
        pages("E26-dossier-024", 4)
        tap("intro.start")
        see("phone.timer", 15)
        snap("E27-telephone-024")
        see("accuse.timeUp", 45)
        pages("E28-temps-ecoule", 2)
    }

    func testEveryScreen() { everyScreen() }
    func testOtherScreens() { otherScreens() }

    func testEveryScreenLargeText() {
        prefix = "GT-"
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityM"]
        everyScreen()
    }

    /// « Affichage agrandi » (iOS' zoomed display) on a small iPhone: 320 points wide. Many parents play like this.
    func testEveryScreenZoomed() {
        prefix = "ZOOM-"
        app.launchArguments += ["-UITestWindow", "320x690"]
        everyScreen()
    }

    func testOtherScreensZoomed() {
        prefix = "ZOOM-"
        app.launchArguments += ["-UITestWindow", "320x690"]
        otherScreens()
    }
}
