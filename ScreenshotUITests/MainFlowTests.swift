import XCTest

/// Plays CONCLUDE : ENQUÊTES on a simulator, like a player would, and keeps a screenshot of every
/// step (published by CI on the `ci/ui-screenshots` branch).
///
/// First launch: Lancement → the Bureau, every mode open → dossier → ouverture → téléphone with its tips → « + Verser au
/// dossier » → Carnet → conclure → vérification → rapport → Qui enquête ? → affectation → Bureau. Then, as a returning player: the apps, the search, pause and
/// resume, the challenge levels, the map, the opening of cases #002–#005, time up and a wrong
/// conclusion with « Reprendre l'enquête ».
final class MainFlowTests: XCTestCase {
    private var app: XCUIApplication!

    /// A returning player, already assigned to the BEN, tutorial seen.
    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = baseArguments + ["-UITestFirstLaunch", "skip"]
        // As in AppStoreScreensTests: the system's log stops Apple's test library on iOS 17.
        if #unavailable(iOS 18.0) { app.launchEnvironment["OS_ACTIVITY_MODE"] = "disable" }
    }

    private let baseArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReset", "YES"]

    // MARK: - English

    /// The phone in English: words, dates, voices and stamps. No French title may be left on these screens.
    func testEnglish() {
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-UITestReset", "YES",
                               "-UITestFirstLaunch", "skip", "-UITestDay", "1", "-UITestDuration", "1800"]
        app.launch()
        wait(element("mode.daily"), 20, "Desk")
        sleep(1)
        snap("EN01-desk")
        tap(element("mode.daily"), "Daily", expecting: element("daily.open"))
        tap(element("daily.open"), "riddle", expecting: element("daily.title"))
        sleep(1)
        snap("EN02-daily")
        reads("Grandma")
        for digit in "1946" { element("daily.key.\(digit)").tap() }
        element("daily.submit").tap()
        wait(element("daily.explanation"), 6, "explanation")
        snap("EN03-daily-explained")
        element("daily.back").tap()
        tap(element("mode.alibi"), "Alibi", expecting: element("alibi.title"))
        sleep(1)
        snap("EN04-alibi")

        tap(element("mode.story"), "Story", expecting: element("story.open"))
        tap(element("story.open"), "open the story", expecting: element("creator.firstName"))
        tapWhenReady(element("creator.template.vincent"), "Vincent Delmas")
        sleep(1)
        snap("EN05-creator")
        tap(element("creator.next"), "Next", expecting: element("creator.confirm"))
        element("creator.confirm").press(forDuration: 1.8)
        if !element("story.scene").waitForExistence(timeout: 6) { element("creator.confirm").press(forDuration: 2.2) }
        let answer = element("story.choice.c01_dutiful")
        playScene(until: answer, "Lacaze's question")
        snap("EN06-story")
        reads("I'll do the work.")
        app.terminate()

        app.launchArguments[app.launchArguments.firstIndex(of: "-UITestReset")! + 1] = "YES"
        app.launch()
        bureau(20, "Desk")
        openCaseFile()
        sleep(1)
        snap("EN07-file")
        openPhone()
        sleep(1)
        snap("EN08-phone")
        openApp("messages")
        sleep(2)
        snap("EN09-messages")
        tap(element("conversation.c_group"), "group", expecting: element("message.m_c_group_038"))
        sleep(1)
        snap("EN10-conversation")
        openApp("calendar")
        sleep(1)
        snap("EN11-calendar")
        openApp("location")
        sleep(3)
        snap("EN12-map")
        dismissUrgentBanner()
        tap(element("phone.recall"), "Reminder", expecting: element("notebook.dossierClose"))
        reads("Marseille")
        snap("EN13-reminder")
        element("notebook.dossierClose").tap()
        openCarnet()
        snap("EN14-notebook")
    }

    private func reads(_ words: String) {
        let text = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", words)).firstMatch
        XCTAssertTrue(text.waitForExistence(timeout: 5), "Not written in English: \(words)")
    }

    // MARK: - Helpers

    private func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    @discardableResult
    private func wait(_ element: XCUIElement, _ timeout: TimeInterval = 10, _ what: String = "") -> XCUIElement {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "Missing: \(what.isEmpty ? element.debugDescription : what)")
        return element
    }

    /// Waits until the element can be tapped and the screen transition has settled, then taps.
    private func tapWhenReady(_ element: XCUIElement, _ what: String) {
        wait(element, 10, what)
        // On the Bureau, a button may still be under the bar of the tabs: XCUITest would touch the tab.
        let bar = self.element("tab.bureau")
        if bar.exists, !["tab.bureau", "tab.investigator", "menu.cases"].contains(element.identifier) {
            for _ in 0..<4 where element.frame.midY > bar.frame.minY - 24 && element.frame.midY < app.frame.height + 600 {
                app.swipeUp(velocity: .slow)
            }
        }
        // Asking whether an element that is still sliding in can be touched is an error: its frame settles first.
        var frame = CGRect.null
        for _ in 0..<12 {
            let now = element.frame
            if !now.isEmpty && now == frame { break }
            frame = now
            usleep(250_000)
        }
        let hittable = expectation(for: NSPredicate(format: "hittable == true"), evaluatedWith: element)
        let ready = XCTWaiter().wait(for: [hittable], timeout: 5) == .completed
        usleep(700_000) // screen transitions last up to 0.7 s
        if ready {
            element.tap()
        } else {
            // XCUITest sometimes reports a visible SwiftUI element as not hittable right after an
            // animation: tap its centre. The caller still checks that the expected result appears.
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }

    /// Taps, and taps once more if the expected result did not appear (a tap during an animation
    /// can be swallowed by SwiftUI).
    private func tap(_ element: XCUIElement, _ what: String, expecting result: XCUIElement, timeout: TimeInterval = 6) {
        tapWhenReady(element, what)
        if !result.waitForExistence(timeout: 4) {
            snap("retry-\(what)")
            if element.exists { element.tap() }
        }
        wait(result, timeout, "après « \(what) »")
    }

    /// The Bureau (h01: ENQUÊTES · ALIBI · HISTOIRE) → the ENQUÊTES desk (h02). Also accepts
    /// already being on h02.
    @discardableResult
    private func bureau(_ timeout: TimeInterval = 20, _ what: String = "Bureau") -> XCUIElement {
        let title = element("home.title")
        let either = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier IN %@", ["mode.investigations", "home.title"])).firstMatch
        wait(either, timeout, what)
        if !title.exists {
            tap(element("mode.investigations"), "Enquêtes", expecting: title)
        }
        return title
    }

    /// An urgent notification covers the phone with a scrim until it is dismissed.
    private func dismissUrgentBanner() {
        if app.buttons["banner.open"].exists {
            snap("urgent-banner")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75)).tap()
            _ = app.buttons["banner.open"].waitForNonExistence(timeout: 3)
        }
    }

    private func goHome() {
        dismissUrgentBanner()
        element("phone.home").tap()
    }

    private func openApp(_ id: String) {
        goHome()
        let tile = wait(element("app.\(id)"), 5, "app tile \(id)")
        // On a slow Mac the home screen may still be sliding in, or a banner passing over the tile.
        let deadline = Date().addingTimeInterval(6)
        while !tile.isHittable, Date() < deadline { usleep(300_000) }
        let count = element("app.notifications")
        let before = count.exists ? count.label : ""
        tile.tap()
        // A notification that slides under the finger takes the touch, as on any phone: once more.
        // Still on the home screen without one, the touch was lost: that is a defect, and the caller fails.
        if element("app.title").waitForExistence(timeout: 4) { return }
        let urgent = app.buttons["banner.open"].exists
        // An urgent one is put away by a touch beside it: nothing is left on screen, but the phone counts one more.
        let putAway = count.exists && count.label != before
        print("openApp \(id): touch taken, urgent \(urgent), notifications « \(before) » -> « \(count.exists ? count.label : "-") »")
        guard urgent || putAway || !tile.exists || element("phone.banner").exists else { return }
        snap("retry-notification-\(id)")
        for _ in 0..<10 where !urgent && element("phone.banner").exists { sleep(1) }
        goHome()
        wait(tile, 5, "app tile \(id)").tap()
    }

    /// Opens an app from the home screen and checks it announces itself in its header.
    private func visitApp(_ id: String, _ title: String, _ shot: String) {
        openApp(id)
        let header = wait(element("app.title"), 5, "en-tête de l'app \(id)")
        XCTAssertEqual(header.label, title, "L'app ouverte devrait s'annoncer « \(title) »")
        snap(shot)
    }

    private func scrollTo(_ element: XCUIElement, maxSwipes: Int = 12) {
        var swipes = 0
        while !(element.exists && element.isHittable) && swipes < maxSwipes {
            // Already above the screen (a conversation opens on its last message): go back up to it.
            if element.exists, element.frame.maxY < app.frame.height * 0.2 {
                app.swipeDown()
            } else {
                app.swipeUp()
            }
            swipes += 1
        }
        XCTAssertTrue(element.exists && element.isHittable, "Could not scroll to \(element.debugDescription)")
    }

    /// « Valider ma réponse », all of it on the screen: its middle may still be under the edge.
    private func scrollToSubmit() {
        scrollTo(element("daily.submit"))
        for _ in 0..<3 where element("daily.submit").frame.maxY > app.frame.height - 40 {
            app.swipeUp(velocity: .slow)
            usleep(600_000)
        }
    }

    /// Long press (0.5 s in the game, the shortcut) files at once → the « PIÈCE nn · Versée au
    /// dossier » sheet → [Continuer] (it also closes by itself after 2.5 s outside UI-test resets).
    private func file(_ target: XCUIElement, _ name: String) {
        dismissUrgentBanner()
        let confirm = element("filing.confirm")
        bringBelowHeader(target)
        target.press(forDuration: 0.9)
        if !confirm.waitForExistence(timeout: 4) {
            snap("retry-verser-\(name)")
            dismissUrgentBanner()
            bringBelowHeader(target)
            target.press(forDuration: 1.2)
        }
        wait(confirm, 5, "feuille « Pièce versée au dossier »")
        snap(name)
        if confirm.exists { confirm.tap() }
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5), "La feuille de versement ne se ferme pas")
    }

    /// Half a tall bubble can be under the conversation's header, where a press on its middle is lost.
    private func bringBelowHeader(_ target: XCUIElement) {
        for _ in 0..<4 where target.exists && target.frame.midY < app.frame.height * 0.2 {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.4))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.6)))
        }
    }

    /// The main way (§6-04): a tap selects the element, « + Verser au dossier » appears under it.
    private func fileWithBadge(_ target: XCUIElement, _ name: String) {
        dismissUrgentBanner()
        let badge = element("evidence.file")
        // Tap the text of the message (its photo, if any, opens the photo).
        wait(target, 10, "élément à verser")
        usleep(700_000)
        target.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.93)).tap()
        if !badge.waitForExistence(timeout: 3), target.exists {
            snap("retry-selection-\(name)")
            target.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.93)).tap()
        }
        wait(badge, 5, "« + Verser au dossier »")
        snap(name + "-badge")
        let confirm = element("filing.confirm")
        tap(badge, "Verser au dossier", expecting: confirm)
        snap(name)
        if confirm.exists { confirm.tap() }
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5), "La feuille de versement ne se ferme pas")
    }

    /// The dossier bar counts the pieces filed.
    private func assertPieces(_ n: Int) {
        let bar = wait(element("phone.bar"), 5, "barre du dossier")
        let counted = expectation(for: NSPredicate(format: "label CONTAINS %@", "\(n) pièce"), evaluatedWith: bar)
        XCTAssertEqual(XCTWaiter().wait(for: [counted], timeout: 5), .completed, "La barre devrait compter \(n) pièce(s) : « \(bar.label) »")
    }

    private func openCarnet() {
        dismissUrgentBanner()
        tap(element("phone.carnet"), "Carnet", expecting: element("notebook.title"))
    }

    /// Carnet › PIÈCES: piece `n` accuses (or clears) a suspect.
    private func link(piece n: Int, to suspect: String, accuses: Bool = true) {
        element("notebook.tab.pieces").tap()
        let stance = element(accuses ? "notebook.accuses.\(n)" : "notebook.clears.\(n)")
        let chip = element("notebook.suspectChip.\(suspect)")
        scrollTo(stance, maxSwipes: 6)
        tap(stance, "L'accuse / Le disculpe (pièce \(n))", expecting: chip)
        // The list opens under the piece: its end may be behind « Conclure l'enquête », and iOS 17 would touch that.
        let conclude = element("notebook.accuse")
        for _ in 0..<4 where conclude.exists && chip.frame.maxY > conclude.frame.minY - 12 {
            app.swipeUp(velocity: .slow)
            usleep(600_000)
        }
        tapWhenReady(chip, "suspect \(suspect)")
        usleep(600_000)
    }

    /// Selects a suspect card on the conclusion screen (checked through its "selected" trait).
    private func choose(_ suspect: XCUIElement) {
        tapWhenReady(suspect, "suspect")
        if !suspect.isSelected {
            usleep(500_000)
            suspect.tap()
        }
        XCTAssertTrue(suspect.isSelected, "Le suspect n'est pas sélectionné")
    }

    /// « MAINTENIR : {PRÉNOM} EST RESPONSABLE » (1.2 s): hold well past the threshold, once more if needed.
    /// Then the confrontation, all let go (`confront` false: the test plays it itself).
    private func holdToConclude(confront: Bool = true) {
        let hold = element("accuse.hold")
        let verification = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier IN %@", ["verify.view", "result.read", "result.report", "confront.view"])).firstMatch
        wait(hold, 5, "bouton maintenir")
        usleep(500_000)
        hold.press(forDuration: 2.2)
        if !verification.waitForExistence(timeout: 5) {
            snap("retry-maintenir")
            hold.press(forDuration: 2.6)
        }
        wait(verification, 8, "vérification du dossier")
        if confront && element("confront.view").exists { passConfrontation() }
    }

    private func passConfrontation() {
        for step in 1...3 {
            tap(element("confront.continue"), "Continuer (\(step))", expecting: element("confront.pass"))
            tap(element("confront.pass"), "Laisser passer (\(step))", expecting: element("confront.continue"))
        }
        tap(element("confront.continue"), "Continuer", expecting: element("confront.maintain"))
        element("confront.maintain").tap()
    }

    /// Vérification (1.8 s, three lines) → the report, by itself (its verdict badge is "result.read").
    private func readReport(_ shot: String) {
        wait(element("result.read"), 15, "le rapport après la vérification")
        wait(element("result.report"), 5, "le rapport")
        sleep(1)
        snap(shot)
    }

    /// Carnet → CONCLURE → the conclusion screen.
    private func concludeFromCarnet() {
        openCarnet()
        let conclude = element("notebook.accuse")
        let title = element("accuse.title")
        tapWhenReady(conclude, "Conclure l'enquête")
        let anyway = element("notebook.concludeAnyway")
        if anyway.waitForExistence(timeout: 2) { anyway.tap() }
        wait(title, 8, "écran de conclusion")
    }

    /// Designates Emma (#001's culprit) from the Carnet, reads the report and files the case.
    private func concludeEmmaAndFile(_ shot: String) {
        concludeFromCarnet()
        choose(element("accuse.suspect.s_emma"))
        holdToConclude()
        readReport(shot)
        let fileIt = element("result.file")
        scrollTo(fileIt)
        fileIt.tap()
        bureau(10, "retour au Bureau")
    }

    /// Reads the phone's clock and the timer: clock = 10:00 + time spent (±1 min at a minute boundary).
    private func assertPhoneClockMatchesTimer(caseDurationSeconds: Int, startMinuteOfDay: Int) {
        let clock = wait(element("phone.clock"), 5, "horloge du téléphone").label   // "10:02"
        let left = secondsLeft()
        let digits = clock.filter { $0.isNumber || $0 == ":" }
        let parts = digits.suffix(5).split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2, left >= 0 else {
            return XCTFail("Horloge ou chrono illisible : « \(clock) » / \(left) s")
        }
        let spent = caseDurationSeconds - left
        let expected = startMinuteOfDay + spent / 60
        let shown = parts[0] * 60 + parts[1]
        XCTAssertTrue(abs(shown - expected) <= 1, "Horloge \(clock) incohérente avec le chrono (\(left) s restantes)")
    }

    /// Seconds left, from the timer's label or value ("06:31" somewhere in it).
    private func secondsLeft() -> Int {
        let timer = element("phone.timer")
        for text in [timer.value as? String ?? "", timer.label] {
            if let range = text.range(of: #"\d{2}:\d{2}"#, options: .regularExpression) {
                let parts = text[range].split(separator: ":").compactMap { Int($0) }
                if parts.count == 2 { return parts[0] * 60 + parts[1] }
            }
        }
        return -1
    }

    /// Bureau → the case file (briefing) of a case.
    private func openCaseFile(_ id: String = "case_001", shot: String? = nil) {
        // Its main button: « Ouvrir le téléphone », or « Reprendre l'enquête » when it is in progress.
        let start = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier IN %@", ["intro.start", "intro.resume"])).firstMatch
        let row = element("case.\(id)")
        if row.waitForExistence(timeout: 3) {
            scrollTo(row)
            if let shot { snap(shot) }
            tap(row, "dossier \(id)", expecting: start)
        } else if element("home.start").waitForExistence(timeout: 3) {
            // The featured case card of the Bureau (the next case to open).
            tap(element("home.start"), "Ouvrir le dossier", expecting: start)
        } else {
            // A case just classified stays on the Bureau's card (« ✓ Résolue »): its file is in the Archives.
            tap(element("menu.cases"), "Archives", expecting: element("case.\(id)"))
            let card = element("case.\(id)")
            scrollTo(card)
            tap(card, "dossier \(id) (Archives)", expecting: start)
        }
    }

    /// From the briefing to the phone: the opening (one notification, 3 s) hands over by itself.
    private func openPhone(_ what: String = "Ouvrir le téléphone") {
        tapWhenReady(element("intro.start"), what)
        wait(element("phone.timer"), 15, "le téléphone de l'enquête")
    }

    private func startCase() {
        app.launch()
        bureau(20, "Bureau")
        snap("01-bureau")
        openCaseFile()
        sleep(1)
        snap("02-dossier")
        openPhone()
    }

    /// « ‹ Dossier » (the investigation bar): confirm, back to the case file, which offers to resume.
    private func pauseInvestigation() {
        dismissUrgentBanner()
        tapWhenReady(element("phone.quit"), "Mettre en pause")
        let confirm = element("pause.confirm")
        if !confirm.waitForExistence(timeout: 4) {
            // A live notification can land on the tap: clear it and ask again.
            snap("retry-pause")
            dismissUrgentBanner()
            tapWhenReady(element("phone.quit"), "Mettre en pause (2e essai)")
        }
        wait(confirm, 5, "« Mettre l'enquête en pause ? »")
        confirm.tap()
    }

    // MARK: - First launch: 1 tap to the phone, the tutorial of #001, the assignment

    func testFirstLaunchToTheBureau() {
        app.launchArguments = baseArguments + ["-UITestFirstLaunch", "show"]
        app.launch()
        snap("F00-studio")

        // The Bureau at once: the three modes, all of them open, and #001 on the desk.
        wait(element("mode.investigations"), 20, "Bureau au premier lancement")
        XCTAssertFalse(element("who.continue").exists, "Le choix de l'enquêteur vient après la première affaire")
        sleep(1)
        snap("F01-premier-ecran")
        tap(element("mode.alibi"), "Alibi", expecting: element("alibi.title"))
        sleep(1)
        snap("F01b-alibi-ouvert")
        tap(element("mode.daily"), "Défi", expecting: element("daily.open"))
        sleep(1)
        snap("F01e-defi-ouvert")
        tap(element("mode.story"), "Histoire", expecting: element("story.open"))
        sleep(1)
        snap("F01c-histoire-ouverte")
        tap(element("mode.investigations"), "Enquêtes", expecting: element("home.start"))
        XCTAssertTrue(element("case.case_002").exists, "Les autres enquêtes sont ouvertes")
        let launched = Date()
        tap(element("home.start"), "Ouvrir le dossier", expecting: element("intro.start"))
        XCTAssertTrue(element("briefing.voice").waitForExistence(timeout: 4), "Le vocal de Lacaze est sur le dossier")
        snap("F01d-dossier")
        // Nothing in the file is required: from its button, the phone is there within seconds.
        // Asked once, before the very first phone: with or without a countdown.
        tap(element("intro.start"), "Examiner le téléphone", expecting: element("pace.calm"))
        sleep(1)
        snap("F01g-comment-enqueter")
        tapWhenReady(element("pace.detective"), "Défi")
        wait(element("opening.view"), 5, "l'ouverture")
        usleep(900_000)
        snap("F02-ouverture")
        wait(element("phone.timer"), 10, "le téléphone de l'enquête")
        XCTAssertTrue(Date().timeIntervalSince(launched) < 60, "Du Bureau au téléphone en moins de 60 s")
        XCTAssertTrue(secondsLeft() >= 8 * 60 - 8, "Le chrono démarre quand le téléphone est en main (\(secondsLeft()) s)")
        let bubble1 = wait(element("coach.bubble.1"), 6, "bulle 1 EXPLORER")
        snap("F05-telephone-bulle-1")

        // Bubble 1 never blocks: tapping Messages answers it.
        tap(element("app.messages"), "Messages", expecting: element("conversation.c_emma"))
        XCTAssertTrue(bubble1.waitForNonExistence(timeout: 3), "La bulle 1 disparaît quand on ouvre une app")
        let alibi = element("message.m_emma_2230")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: alibi)

        // Bubble 2 after 2 s of reading in a conversation that holds a piece.
        if element("coach.bubble.2").waitForExistence(timeout: 6) {
            sleep(1) // the conversation settles on the message
            snap("F06-bulle-2")
        }
        scrollTo(alibi, maxSwipes: 4)
        fileWithBadge(alibi, "F07-feuille-verser")
        XCTAssertFalse(element("coach.bubble.2").exists, "Verser la pièce ferme la bulle 2")
        wait(element("piece.badge"), 5, "étiquette « PIÈCE 01 » sur le message")
        assertPieces(1)
        sleep(1)
        snap("F08-piece-versee")

        // 08 · Carnet: bubble 3 above CONCLURE, the piece on top, L'ACCUSE → Emma.
        openCarnet()
        wait(element("notebook.row"), 5, "la pièce dans le carnet")
        if element("coach.bubble.3").waitForExistence(timeout: 3) {
            snap("F09-carnet-bulle-3")
        }
        link(piece: 1, to: "s_emma")
        XCTAssertFalse(element("coach.bubble.3").exists, "Relier une pièce ferme la bulle 3")
        snap("F10-piece-reliee")

        // 09 · Conclusion: named button, hold 1.2 s.
        tapWhenReady(element("notebook.accuse"), "Conclure l'enquête")
        let emma = wait(element("accuse.suspect.s_emma"), 8, "écran de conclusion")
        snap("F11-conclusion")
        choose(emma)
        let hold = element("accuse.hold")
        XCTAssertTrue(hold.label.uppercased().contains("EMMA"), "Le bouton nomme la personne désignée (\(hold.label))")
        snap("F12-conclusion-emma")
        // A short press sends nothing.
        hold.press(forDuration: 0.3)
        sleep(1)
        XCTAssertTrue(element("accuse.title").exists, "Relâcher avant 1,2 s n'envoie rien")
        holdToConclude()

        // 10–11 · Verification, stamp, report.
        readReport("F13-verification-resolu")
        sleep(1)
        snap("F14-rapport")
        XCTAssertTrue(element("result.keyEvidence").exists, "Pièces clés du rapport")
        let fileIt = element("result.file")
        scrollTo(fileIt)

        // 12 · Assignment (once), then 13 · the Bureau.
        XCTAssertTrue(element("result.share").exists, "Défier un ami")
        tap(fileIt, "Classer le dossier", expecting: element("who.continue"), timeout: 10)
        let elise = element("who.elise")
        XCTAssertTrue(elise.isSelected, "Élise est présélectionnée")
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'BEN-0'")).firstMatch.exists, "Aucun matricule avant l'affectation")
        snap("F14b-qui-enquete")
        tapWhenReady(element("who.vincent"), "Vincent")
        XCTAssertTrue(element("who.vincent").isSelected, "Vincent choisi")
        tapWhenReady(elise, "Élise")
        tap(element("who.continue"), "Continuer", expecting: element("assignment.desk"), timeout: 10)
        sleep(2)
        snap("F15-affectation")
        tap(element("assignment.desk"), "Aller au Bureau", expecting: element("mode.investigations"))
        sleep(1)
        snap("F16-bureau")
        XCTAssertTrue(element("desk.next").exists, "L'affaire suivante est proposée")
        bureau()

        // The profile now shows the service number and the rank.
        tap(element("tab.investigator"), "Enquêteur", expecting: element("profile.changeIdentity"))
        sleep(1)
        snap("F17-profil")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'BEN-04821'")).firstMatch.exists,
                      "Le matricule apparaît après l'affectation")

        // The app as it appears on the iPhone's home screen: « Conclude » under its icon.
        XCUIDevice.shared.press(.home)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        var icon = springboard.icons["Conclude"]
        for _ in 0..<3 where !icon.waitForExistence(timeout: 3) {
            springboard.swipeLeft()
            icon = springboard.icons["Conclude"]
        }
        XCTAssertTrue(icon.exists, "L'icône « Conclude » devrait être sur l'écran d'accueil")
        snap("F18-icone-ecran-accueil-ios")

        // Next launch: straight to the Bureau, no title, no assignment again.
        app.terminate()
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReminders", "NO"]
        app.launch()
        bureau(20, "Bureau au lancement suivant")
        XCTAssertFalse(element("title.start").exists, "Pas d'écran titre après l'affectation")
    }

    /// A new player's first case solved: « Qui enquête ? », the assignment, the Bureau, then Apple's request.
    /// Whatever its mark: the first case solved is a good moment.
    func testReviewAfterTheFirstCaseSolved() {
        app.launchArguments = baseArguments + ["-UITestFirstLaunch", "show", "-UITestReview", "YES"]
        app.launch()
        tap(wait(element("home.start"), 20, "Bureau"), "Ouvrir le dossier", expecting: element("intro.start"))
        tap(element("intro.start"), "Examiner le téléphone", expecting: element("pace.detective"))
        tapWhenReady(element("pace.detective"), "Défi")
        wait(element("phone.timer"), 15, "le téléphone de l'enquête")
        concludeFromCarnet()
        choose(element("accuse.suspect.s_emma"))
        holdToConclude()
        readReport("V1-rapport")
        let fileIt = element("result.file")
        scrollTo(fileIt)
        tap(fileIt, "Classer le dossier", expecting: element("who.continue"), timeout: 10)
        sleep(4) // longer than the request's delay: it must not be lost on these screens
        tap(element("who.continue"), "Continuer", expecting: element("assignment.desk"), timeout: 10)
        sleep(3)
        snap("V2-affectation")
        element("assignment.desk").tap()
        wait(element("mode.investigations"), 10, "le Bureau")
        // Apple's sheet belongs to the app or to the system, depending on the iOS version.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let later = NSPredicate(format: "label IN {'Plus tard', 'Not Now', 'Pas maintenant'}")
        let inApp = app.buttons.matching(later).firstMatch, inSystem = springboard.buttons.matching(later).firstMatch
        let shown = inApp.waitForExistence(timeout: 20) || inSystem.waitForExistence(timeout: 5)
        sleep(2)
        snap("V3-demande-d-avis")
        XCTAssertTrue(shown, "La demande d'avis d'Apple s'affiche au Bureau")
    }

    // MARK: - The phone, the pieces, the Carnet, the hints, concluding early

    func testMainPathSolvedEarly() {
        startCase()
        snap("04-telephone-accueil")
        XCTAssertFalse(element("coach.bubble.1").exists, "Pas de bulle pour un joueur qui connaît le jeu")

        // The timer really counts down.
        let before = secondsLeft()
        sleep(3)
        XCTAssertTrue(secondsLeft() < before, "Le chrono ne bouge pas")

        // The phone keeps living: Lucas writes 25 s in.
        wait(element("phone.banner"), 40, "notification en direct")
        snap("05-notification")

        // Messages → Emma → file her 22:30 "alibi" message.
        openApp("messages")
        wait(element("conversation.c_emma"), 5, "conversation Emma")
        snap("06-messages")
        let alibi = element("message.m_emma_2230")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: alibi)
        snap("07-conversation")
        file(alibi, "08-verser-au-dossier")
        assertPieces(1)
        snap("09-piece-versee")

        // Filing the same piece again: « déjà au dossier » → see it in the Carnet.
        _ = element("phone.toast").waitForNonExistence(timeout: 4)
        alibi.press(forDuration: 0.9)
        let viewIt = element("filing.viewInCarnet")
        if viewIt.waitForExistence(timeout: 4) {
            snap("09b-deja-au-dossier")
            tap(viewIt, "Voir la pièce", expecting: element("notebook.title"))
            // « Voir la pièce » opens the Carnet on that piece's detail.
            let detailClose = element("piece.detail.close")
            if detailClose.waitForExistence(timeout: 4) {
                snap("09c-voir-la-piece")
                detailClose.tap()
                _ = detailClose.waitForNonExistence(timeout: 4)
            }
            tapWhenReady(element("notebook.close"), "‹ Téléphone")
            XCTAssertTrue(element("notebook.title").waitForNonExistence(timeout: 5), "Le carnet ne se ferme pas")
        }

        // Photos → the photo "at home" → analyse its metadata.
        openApp("photos")
        snap("10-photos")
        let couch = element("photo.p_emma_couch")
        scrollTo(couch)
        let analyze = element("photo.analyze")
        tap(couch, "photo d'Emma", expecting: analyze)
        snap("11-photo")
        analyze.tap()
        sleep(1)
        snap("12-photo-analysee")

        // Every app says where the player is (icon + name in its header).
        visitApp("notifications", "Notifications", "13-notifications")
        visitApp("calendar", "Calendrier", "13c-calendrier")
        visitApp("location", "Carte", "13d-carte")
        visitApp("phone", "Téléphone", "13e-appels")
        visitApp("mail", "Mail", "13f-mail")
        visitApp("browser", "Navigateur", "13g-navigateur")
        visitApp("contacts", "Contacts", "13h-contacts")
        visitApp("notes", "Notes", "13i-notes")
        visitApp("trash", "Corbeille", "13j-corbeille")
        visitApp("settings", "Réglages", "13k-reglages")

        // The phone's clock runs with the investigation: start time (10:00) + time spent on the timer.
        goHome()
        assertPhoneClockMatchesTimer(caseDurationSeconds: 480, startMinuteOfDay: 10 * 60)
        snap("13b-horloge")

        // Carnet: PIÈCES · SUSPECTS · CHRONOLOGIE.
        openCarnet()
        wait(element("notebook.row"), 5, "pièce dans le carnet")
        sleep(1)
        snap("14-carnet-pieces")
        link(piece: 1, to: "s_emma")
        snap("15-carnet-liee")
        element("notebook.tab.suspects").tap()
        wait(element("notebook.suspect.s_emma"), 5, "fiche d'Emma")
        sleep(1)
        snap("15a-carnet-suspects")
        element("notebook.tab.chrono").tap()
        sleep(1)
        snap("15b-carnet-chronologie")

        // Help: each hint costs points on the final note, never time.
        tap(element("notebook.hint"), "Indice", expecting: element("hints.close"))
        sleep(1)
        snap("15c-indice")
        element("hints.close").tap()
        XCTAssertTrue(element("hints.close").waitForNonExistence(timeout: 5), "L'indice ne se ferme pas")
        element("notebook.close").tap()
        XCTAssertTrue(element("notebook.title").waitForNonExistence(timeout: 5), "Le carnet ne se ferme pas")

        // Conclude early, from the Carnet.
        concludeFromCarnet()
        snap("17-conclusion")
        choose(element("accuse.suspect.s_emma"))
        snap("18-conclusion-emma")
        holdToConclude()
        readReport("19-verification")
        sleep(1)
        snap("20-rapport")
        XCTAssertTrue(element("result.keyEvidence").exists, "Le rapport liste les pièces clés")
        let fileIt = element("result.file")
        scrollTo(fileIt)
        snap("20b-rapport-bas")
        fileIt.tap()

        // Back on the Bureau; the case is in the Archives.
        bureau(10, "Bureau")
        snap("21-bureau-apres")
        tap(element("menu.cases"), "Archives", expecting: element("case.case_001"))
        sleep(1)
        snap("23-archives")
    }

    // MARK: - The last investigation solved: thanks, share, review

    func testThanksAfterTheLastInvestigation() {
        app.launchArguments += ["-UITestSolved", "case_002,case_003,case_004,case_005,case_006,case_007,case_008,case_009,case_010,case_011,case_012,case_013,case_014,case_015,case_016,case_017,case_018,case_019,case_020,case_021,case_022,case_023,case_024"]
        startCase()
        concludeFromCarnet()
        choose(element("accuse.suspect.s_emma"))
        holdToConclude()
        readReport("T1-dernier-rapport")
        let fileIt = element("result.file")
        scrollTo(fileIt)
        fileIt.tap()
        wait(element("thanks.view"), 10, "écran de remerciement")
        sleep(1)
        snap("T2-remerciement")
        XCTAssertTrue(element("thanks.review").exists, "L'avis App Store")
        XCTAssertTrue(element("thanks.share").exists, "Le partage")
        element("thanks.desk").tap()
        bureau(10, "retour au Bureau")
        snap("T3-bureau-tout-classe")
    }

    // MARK: - A new version

    /// « Mise à jour disponible » under the greeting, and only when the App Store is ahead.
    func testUpdateAvailable() {
        app.launchArguments += ["-UITestStoreVersion", "99.0"]
        app.launch()
        bureau(20, "Bureau")
        let slip = wait(element("home.update"), 5, "« Mise à jour disponible »")
        XCTAssertTrue(slip.label.contains("99.0"), "Le numéro de la version : \(slip.label)")
        XCTAssertTrue(slip.isHittable, "Le bouton se touche")
        sleep(1)
        snap("U1-mise-a-jour")
        app.terminate()

        app.launchArguments += ["-UITestStoreVersion", "1.0"]
        app.launch()
        bureau(20, "Bureau")
        sleep(2)
        XCTAssertFalse(element("home.update").exists, "Rien à proposer : l'App Store est en retard")
    }

    /// « Quoi de neuf »: once after the update, never to a new player.
    func testNewsAfterAnUpdate() {
        app.launchArguments += ["-UITestNews", "YES"]
        app.launch()
        wait(element("news.view"), 20, "« Quoi de neuf »")
        sleep(1)
        snap("U2-quoi-de-neuf")
        element("news.close").tap()
        bureau(10, "Bureau")

        // The next launch says nothing more.
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReminders", "NO", "-UITestNews", "YES"]
        app.launch()
        bureau(20, "Bureau")
        sleep(3)
        XCTAssertFalse(element("news.view").exists, "Une seule fois")
        app.terminate()

        // A brand-new player has nothing to catch up on.
        app.launchArguments = baseArguments + ["-UITestFirstLaunch", "show", "-UITestNews", "YES"]
        app.launch()
        bureau(20, "Bureau")
        sleep(3)
        XCTAssertFalse(element("news.view").exists, "Rien pour un nouveau joueur")
    }

    // MARK: - Avis de recherche

    /// « Ouvrir » on an event of the App Store: the « Disparus » desk, from a closed game, from a page of the
    /// Bureau, and never over an investigation.
    func testLinkOfAnEvent() throws {
        let link = try XCTUnwrap(URL(string: "conclude://disparus"))
        func open(_ url: URL) {
            // Through iOS, as the App Store does: `app.open` would start the game again.
            XCUIDevice.shared.system.open(url)
            let question = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
            if question.waitForExistence(timeout: 2) { question.buttons.element(boundBy: question.buttons.count - 1).tap() }
        }
        app.launch()
        bureau(20, "Bureau")
        app.terminate()
        open(link)
        wait(element("search.folder"), 20, "les avis de recherche, depuis le jeu fermé")
        snap("L1-lien-jeu-ferme")

        tap(element("tab.investigator"), "Enquêteur", expecting: element("profile.changeIdentity"))
        open(link)
        wait(element("search.folder"), 10, "les avis de recherche, depuis le profil")
        snap("L1b-lien-depuis-le-profil")

        startCase()
        open(link)
        sleep(2)
        XCTAssertTrue(element("phone.timer").exists, "Une enquête en cours n'est pas quittée")
        snap("L2-lien-en-enquete")
    }

    /// « Disparus »: a first search with two traces and the right place (three stars), then the next one lost
    /// on purpose: both endings, the stars, the levels and the statistics.
    func testSearchMode() {
        app.launch()
        wait(element("mode.search"), 20, "onglet Disparus")
        tap(element("mode.search"), "Disparus", expecting: element("search.start"))
        sleep(1)
        snap("S01-disparus")
        XCTAssertFalse(element("search.express").isEnabled, "L'alerte express attend trois recherches")
        tap(element("search.start"), "Ouvrir l'avis", expecting: element("search.name"))
        sleep(1)
        snap("S02-avis")
        for trace in ["gm", "cam"] { ask(trace) }
        snap("S03-releves")
        choose("piscine")
        tapWhenReady(element("search.strike"), "Rayer")
        sleep(1)
        snap("S04-raye")
        XCTAssertFalse(element("search.send").isEnabled, "On n'envoie personne dans un lieu rayé")

        // Left and taken up again: the traces and the strikes are still there.
        element("search.back").tap()
        wait(element("search.start"), 6, "Reprendre la recherche")
        tap(element("search.start"), "Reprendre", expecting: element("search.name"))
        XCTAssertTrue(element("search.asked.gm").waitForExistence(timeout: 3), "Le relevé demandé est gardé")

        send("biblio")
        wait(element("search.stars"), 8, "les étoiles")
        XCTAssertEqual(element("search.stars").label, "3 étoiles sur 3")
        sleep(1)
        snap("S05-retrouve")
        tap(element("search.next"), "Avis suivant", expecting: element("search.tracesLeft"))

        // Two teams sent to the wrong places: found by somebody else, everything explained.
        let places = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'search.place.'"))
        let ids = Set(places.allElementsBoundByIndex.map(\.identifier)).sorted().map { String($0.dropFirst("search.place.".count)) }
        XCTAssertGreaterThanOrEqual(ids.count, 4, "Les lieux du plan")
        for id in ids where !element("search.ending").exists { send(id) }
        wait(element("search.ending"), 6, "la fin de la recherche")
        sleep(1)
        snap("S06-fin")
        element("search.back").tap()
        wait(element("search.start"), 6, "le dossier Disparus")
        wait(element("home.duty"), 5, "la bande de service")
        for _ in 0..<4 where !element("home.week").isHittable { app.swipeUp(velocity: .slow) }
        snap("S07-bureau")
    }

    private func ask(_ trace: String) {
        let row = element("search.trace.\(trace)")
        scrollTo(row)
        row.tap()
        wait(element("search.asked.\(trace)"), 5, "le relevé \(trace)")
    }

    private func choose(_ place: String) {
        let mark = element("search.place.\(place)")
        for _ in 0..<4 where !mark.isHittable { app.swipeDown(velocity: .slow) }
        tap(mark, place, expecting: element("search.placeNote"))
        for _ in 0..<3 where !element("search.send").isHittable { app.swipeUp(velocity: .slow) }
    }

    private func send(_ place: String) {
        choose(place)
        tap(element("search.send"), "Envoyer", expecting: element("search.confirm"))
        element("search.confirm").tap()
        sleep(1)
    }

    /// « Alerte express » opens after three searches; without a clock for who investigates « Tranquille ».
    func testExpressAlert() {
        app.launchArguments += ["-UITestSearches", "3"]
        app.launch()
        wait(element("mode.search"), 20, "onglet Disparus")
        tap(element("mode.search"), "Disparus", expecting: element("search.express"))
        // The row starts under the tab bar on small screens, where a tap would open another tab.
        let express = element("search.express")
        for _ in 0..<8 where express.frame.maxY > app.frame.maxY * 0.82 { app.swipeUp(velocity: .slow) }
        tap(express, "Alerte express", expecting: element("express.start"))
        sleep(1)
        snap("S10-express-regles")
        tap(element("express.start"), "Commencer", expecting: element("express.round"))
        sleep(1)
        snap("S11-express-alerte")
        let place = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'search.place.'")).firstMatch
        for _ in 0..<3 where !place.isHittable { app.swipeUp(velocity: .slow) }
        tap(place, "un lieu", expecting: element("express.send"))
        // Whatever the answer, play until a mistake: the end of the game always comes.
        for _ in 0..<12 where !element("express.result").exists {
            if !element("express.send").exists {
                for _ in 0..<3 where !place.isHittable { app.swipeUp(velocity: .slow) }
                place.tap()
                _ = element("express.send").waitForExistence(timeout: 3)
            }
            for _ in 0..<3 where !element("express.send").isHittable { app.swipeUp(velocity: .slow) }
            element("express.send").tap()
            sleep(1)
        }
        wait(element("express.result"), 5, "la fin de l'alerte")
        snap("S12-express-fin")
        tap(element("express.again"), "Rejouer", expecting: element("express.round"))
        element("express.back").tap()
        wait(element("search.express"), 6, "le dossier Disparus")
    }

    /// The control centre and the investigator's file: objectives, activity, statistics, distinctions, settings.
    func testCareerAndSettings() {
        app.launchArguments += ["-UITestSolved", "case_001,case_002,case_003,case_004,case_005", "-UITestSearches", "4"]
        app.launch()
        wait(element("home.duty"), 20, "la bande de service")
        sleep(1)
        snap("P01-bureau")
        for (id, name) in [("home.week", "P02-semaine"), ("home.activity", "P03-activite"), ("home.news", "P04-quoi-de-neuf")] {
            for _ in 0..<10 where !element(id).isHittable { app.swipeUp(velocity: .slow) }
            wait(element(id), 5, id)
            snap(name)
        }
        tap(element("home.news"), "Quoi de neuf", expecting: element("news.view"))
        sleep(1)
        snap("P05-page-quoi-de-neuf")
        element("news.close").tap()
        tap(element("tab.investigator"), "Enquêteur", expecting: element("profile.distinctions"))
        sleep(1)
        snap("P06-enqueteur")
        for (id, name) in [("profile.allDistinctions", "P07-distinctions"), ("profile.stats", "P08-statistiques"), ("profile.history", "P09-historique")] {
            for _ in 0..<12 where !element(id).isHittable { app.swipeUp(velocity: .slow) }
            snap(name)
        }
        for _ in 0..<12 where !element("menu.settings").isHittable { app.swipeUp(velocity: .slow) }
        tap(element("menu.settings"), "Paramètres", expecting: element("settings.reminders"))
        snap("P10-parametres")
        for _ in 0..<8 where !element("settings.review").isHittable { app.swipeUp(velocity: .slow) }
        XCTAssertTrue(element("settings.review").exists, "Le bouton pour noter le jeu")
        snap("P11-parametres-suite")
    }

    // MARK: - Phone-wide search

    func testGlobalSearchAcrossApps() {
        startCase()
        let before = secondsLeft()
        tap(element("phone.search"), "Rechercher", expecting: app.textFields.firstMatch)
        snap("60-recherche")
        let field = app.textFields.firstMatch
        field.tap()
        field.typeText("Quai 9\n")

        // Results from several apps, grouped, with chips; the search cost time.
        let calendarResult = element("search.result.calendar:c_quai9")
        wait(calendarResult, 10, "rendez-vous « P. Quai 9 » dans l'agenda")
        wait(element("search.chip.calendar"), 5, "puce Agenda")
        // The browser history too; the deleted message stays out of reach until it is recovered.
        wait(element("search.result.browser:w15"), 5, "recherche « parking quai 9 » du navigateur")
        XCTAssertFalse(element("search.result.message:m_emma_del1").exists, "Un message supprimé ne doit pas être trouvé")
        XCTAssertTrue(before - secondsLeft() >= 8, "Une recherche coûte du temps")
        snap("61-resultats-quai9")

        // Filter by app, then open the calendar result in its app.
        element("search.chip.calendar").tap()
        sleep(1)
        snap("62-filtre-agenda")
        XCTAssertFalse(element("search.result.browser:w15").exists, "Le filtre Agenda doit masquer le navigateur")
        tap(calendarResult, "résultat agenda", expecting: app.staticTexts["P. Quai 9 — E."].firstMatch)
        snap("63-evenement-ouvert")

        // A date in French: "12 sept" finds that Saturday's items.
        goHome()
        tap(element("phone.search"), "Rechercher", expecting: app.textFields.firstMatch)
        let field2 = app.textFields.firstMatch
        field2.tap()
        field2.typeText("12 sept\n")
        wait(element("search.result.calendar:c_quai9"), 10, "recherche par date")
        snap("64-recherche-date")
    }

    // MARK: - Leaving the app during an investigation, then resuming it (02b)

    func testResumeAfterQuittingTheApp() {
        startCase()
        openApp("messages")
        let alibi = element("message.m_emma_2230")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: alibi)
        file(alibi, "50-verser-avant-de-quitter")
        let before = secondsLeft()
        snap("51-avant-de-quitter")

        // Leave the app (it pauses and saves), kill it, stay away 10 s, relaunch without resetting.
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.terminate()
        sleep(10)
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReminders", "NO"]
        app.launch()

        // The Bureau: the case card of the investigation in progress, « Reprendre ».
        let resume = wait(element("home.resume"), 20, "« Reprendre » (carte de l'affaire en cours)")
        XCTAssertFalse(element("title.resume").exists, "Plus d'écran titre")
        sleep(1)
        snap("52-bureau-reprise")
        tap(resume, "Reprendre l'enquête", expecting: element("phone.timer"))

        // Same screen, same pieces; the timer goes on from where it was (time away does not count).
        wait(element("message.m_emma_2230"), 5, "retour dans la conversation d'Emma")
        snap("53-repris-meme-ecran")
        let after = secondsLeft()
        XCTAssertTrue(after <= before && before - after <= 8,
                      "Chrono incohérent après reprise : \(before) s avant, \(after) s après")
        assertPieces(1)
        goHome()
        assertPhoneClockMatchesTimer(caseDurationSeconds: 480, startMinuteOfDay: 10 * 60)
        snap("54-horloge-apres-reprise")

        // The case then ends normally.
        concludeFromCarnet()
        choose(element("accuse.suspect.s_emma"))
        holdToConclude()
        readReport("55-resultat-apres-reprise")

        // Finished: nothing left to resume.
        app.terminate()
        app.launch()
        bureau(20, "Bureau")
        XCTAssertFalse(element("home.resume").exists, "Une affaire terminée ne se reprend pas")
        XCTAssertFalse(element("title.resume").exists)
    }

    // MARK: - Pausing the investigation (saved), resuming from the Bureau and from the case file

    func testQuitAndResume() {
        startCase()
        openApp("messages")
        let alibi = element("message.m_emma_2230")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: alibi)
        file(alibi, "70-verse-avant-pause")

        // ‹ asks first; « Continuer » goes back to the same screen.
        dismissUrgentBanner()
        tapWhenReady(element("phone.quit"), "Mettre en pause")
        let cancel = wait(element("pause.cancel"), 5, "« Mettre l'enquête en pause ? »")
        XCTAssertTrue(element("pause.confirm").exists)
        sleep(1)
        snap("71-pause-confirmation")
        cancel.tap()
        wait(alibi, 5, "retour dans la conversation après « Continuer »")
        let playing = Date()
        let before = secondsLeft()

        // Pause for real: back on the case file, which offers to resume; time away does not count.
        pauseInvestigation()
        // On a slow Mac the way to the pause alone can take 15 s: that is play, measured here.
        let played = Int(Date().timeIntervalSince(playing).rounded(.up))
        let introResume = wait(element("intro.resume"), 10, "« Reprendre l'enquête » sur le dossier")
        sleep(15)
        snap("73-dossier-reprendre")
        tap(introResume, "Reprendre (dossier)", expecting: element("phone.timer"))
        // Read at once: the time away (15 s here, plus the navigation) must not count; what counts is
        // only the play before the pause and the few seconds it takes to read the timer again.
        let after = secondsLeft()
        XCTAssertTrue(after <= before && before - after <= played + 8,
                      "Chrono incohérent : \(before) s avant, \(after) s après, \(played) s jouées")
        wait(element("message.m_emma_2230"), 5, "même écran après reprise")
        assertPieces(1)
        snap("74-repris")

        // Pause again, back to the Bureau, and resume from its case card.
        pauseInvestigation()
        tap(wait(element("intro.close"), 10, "« ‹ Bureau »"), "‹ Bureau", expecting: element("home.resume"))
        snap("72-bureau-reprendre")
        tap(element("home.resume"), "Reprendre l'enquête (Bureau)", expecting: element("phone.timer"))
        wait(element("message.m_emma_2230"), 5, "même écran après reprise depuis le Bureau")
    }

    // MARK: - Challenge levels: same case, three durations, unlocking Expert

    /// The level choice may be folded behind a « NIVEAU » row on the case file.
    private func showLevels(_ level: XCUIElement) {
        if !level.waitForExistence(timeout: 3), element("briefing.level").exists {
            // The case file is taller now: bring « Niveau » on screen first.
            scrollTo(element("briefing.level"))
            tapWhenReady(element("briefing.level"), "Niveau")
        }
        scrollTo(level)
    }

    /// « Où c'était, déjà ? »: the place and time stay above the rim; a tap opens the whole reminder
    /// without leaving the phone, and the clock waits meanwhile.
    func testPlaceReminder() {
        startCase()
        wait(element("phone.recall"), 5, "le lieu de l'affaire, toujours là")
        openApp("messages")
        XCTAssertTrue(element("phone.recall").isHittable, "Le rappel reste visible dans une application")
        snap("75-rappel-dans-une-application")
        // Real time counts, not a fixed margin: on a busy Mac, reading the clock takes seconds by itself.
        let start = Date()
        let before = secondsLeft()
        tap(element("phone.recall"), "Rappel", expecting: element("notebook.dossierClose"))
        let opened = Date()
        sleep(20)
        snap("76-rappel-ouvert")
        XCTAssertTrue(element("brief.recall").exists, "Qui, où, quand")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Marseille'")).count > 0, "La ville est écrite")
        app.swipeUp()
        sleep(1)
        snap("77-rappel-lieux")
        let closing = Date()
        element("notebook.dossierClose").tap()
        XCTAssertTrue(element("notebook.dossierClose").waitForNonExistence(timeout: 4), "Le rappel se ferme")
        let after = secondsLeft()
        let open = closing.timeIntervalSince(opened)
        let running = Date().timeIntervalSince(start) - open
        print("RAPPEL ouvert \(Int(open)) s, hors rappel \(Int(running)) s, chrono \(before) → \(after)")
        XCTAssertTrue(before > 0 && after > 0, "Le chrono se lit : \(before), \(after)")
        XCTAssertTrue(Double(before - after) <= running + 2, "Le chrono attend pendant le rappel (\(Int(open)) s ouvert, \(Int(running)) s hors rappel) : \(before) s avant, \(after) s après")
        wait(element("conversation.c_emma"), 5, "même écran après le rappel")
        element("phone.home").tap()
        openApp("location")
        wait(element("map.pin.scene"), 8, "le lieu de l'affaire en rouge sur la carte")
        snap("78-carte-lieu-rouge")
    }

    func testChallengeLevelsAndReplay() {
        app.launch()
        bureau(20, "Bureau")
        openCaseFile()
        let investigator = element("challenge.investigator")
        let detective = element("challenge.detective")
        let expert = element("challenge.expert")
        showLevels(expert)
        XCTAssertTrue(investigator.label.contains("15:00"), "Enquêteur : 15 min (\(investigator.label))")
        XCTAssertTrue(detective.label.contains("08:00"), "Détective : 8 min (\(detective.label))")
        XCTAssertTrue(expert.label.contains("05:00"), "Expert : 5 min (\(expert.label))")
        XCTAssertTrue(detective.isSelected, "Détective est le niveau proposé par défaut")
        XCTAssertFalse(expert.isEnabled, "Expert est verrouillé tant que l'affaire n'est pas résolue en Détective")
        snap("80-niveaux")

        // Enquêteur: 15 minutes on the clock.
        scrollTo(investigator)
        tapWhenReady(investigator, "Enquêteur")
        XCTAssertTrue(investigator.isSelected, "15 minutes choisies")
        snap("81-niveau-enqueteur")
        openPhone("Ouvrir le téléphone (Enquêteur)")
        XCTAssertTrue(secondsLeft() > 14 * 60, "Enquêteur démarre à 15:00 (\(secondsLeft()) s)")
        concludeEmmaAndFile("82-resolue-enqueteur")

        // Replay at Détective (8 minutes): Expert unlocks.
        openCaseFile()
        showLevels(detective)
        tapWhenReady(detective, "Détective")
        openPhone("Ouvrir le téléphone (Détective)")
        let left = secondsLeft()
        XCTAssertTrue(left > 7 * 60 && left <= 8 * 60, "Détective démarre à 08:00 (\(left) s)")
        concludeEmmaAndFile("84-resolue-detective")
        openCaseFile()
        showLevels(expert)
        XCTAssertTrue(expert.isEnabled, "Expert se débloque après une réussite en Détective")
        tapWhenReady(expert, "Expert")
        snap("85-expert-debloque")
        openPhone("Ouvrir le téléphone (Expert)")
        XCTAssertTrue(secondsLeft() <= 5 * 60, "Expert : 5 minutes")
    }

    /// « Tranquille »: no countdown anywhere, remembered for the next case; then « Défier un ami ».
    func testCalmInvestigationThenShare() {
        app.launch()
        bureau(20, "Bureau")
        openCaseFile()
        let calm = element("challenge.calm")
        showLevels(calm)
        XCTAssertTrue(calm.label.contains("Sans chrono"), "Tranquille : sans chrono (\(calm.label))")
        tapWhenReady(calm, "Tranquille")
        sleep(1)
        snap("86-tranquille-dossier")
        openPhone("Ouvrir le téléphone (Tranquille)")
        XCTAssertEqual(secondsLeft(), -1, "Aucun chrono : \(element("phone.timer").label)")
        openApp("messages")
        sleep(1)
        snap("87-tranquille-telephone")
        element("phone.home").tap()
        pauseInvestigation()
        let resume = wait(element("intro.resume"), 10, "retour au dossier")
        XCTAssertFalse(resume.label.contains(":"), "Reprendre, sans temps restant (\(resume.label))")
        snap("88-tranquille-reprendre")
        tap(resume, "Reprendre", expecting: element("phone.timer"))
        concludeFromCarnet()
        snap("88b-tranquille-conclusion")
        choose(element("accuse.suspect.s_emma"))
        holdToConclude()
        readReport("89-tranquille-rapport")

        let share = element("result.share")
        scrollTo(share)
        tap(share, "Défier un ami", expecting: element("share.card"))
        sleep(1)
        snap("89b-defier-un-ami")
        XCTAssertTrue(element("share.send").isHittable, "Envoyer le défi")
        tap(element("share.close"), "Fermer", expecting: element("result.file"))
        scrollTo(element("result.file"))
        element("result.file").tap()
        bureau(10, "retour au Bureau")
        openCaseFile("case_002")
        XCTAssertTrue(element("briefing.level").label.contains("Tranquille"), "Le choix est gardé (\(element("briefing.level").label))")
    }

    // MARK: - #001 left before its end: the investigator is chosen on the way to the Bureau, once

    /// The reminders are explained after the first thing finished, never before; iOS asks only once the player
    /// said yes. An investigation left open calls them back, and touching the reminder opens its file.
    func testRemindersOfANewPlayer() {
        app.launchArguments = baseArguments + ["-UITestFirstLaunch", "show", "-UITestReminders", "YES",
                                               "-UITestReminderDelay", "6", "-UITestDay", "1"]
        app.launch()
        wait(element("mode.investigations"), 20, "Bureau au premier lancement")
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let question = springboard.alerts.firstMatch
        XCTAssertFalse(question.waitForExistence(timeout: 4), "Rien n'est demandé avant d'avoir joué")
        XCTAssertFalse(element("offer.view").exists, "Rien n'est proposé avant d'avoir joué")

        tap(element("mode.daily"), "Défi", expecting: element("daily.open"))
        tap(element("daily.open"), "Ouvrir", expecting: element("daily.title"))
        for digit in "1946" { element("daily.key.\(digit)").tap() }
        element("daily.submit").tap()
        wait(element("daily.explanation"), 6, "l'explication")
        element("daily.back").tap()
        wait(element("offer.view"), 10, "la page qui explique les rappels")
        sleep(1)
        snap("F19-page-des-rappels")
        element("offer.accept").tap()
        XCTAssertTrue(question.waitForExistence(timeout: 8), "iOS demande l'autorisation après « Activer les rappels »")
        snap("F20-demande-de-rappels")
        // « Refuser » then « Autoriser », in the simulator's language.
        question.buttons.element(boundBy: question.buttons.count - 1).tap()
        XCTAssertTrue(question.waitForNonExistence(timeout: 5), "La question se ferme")
        bureau(10, "Bureau")

        openCaseFile()
        tap(element("intro.start"), "Examiner le téléphone", expecting: element("pace.detective"))
        tapWhenReady(element("pace.detective"), "Défi")
        wait(element("phone.timer"), 15, "le téléphone de l'enquête")
        pauseInvestigation()
        tap(wait(element("intro.close"), 10, "« ‹ Bureau »"), "‹ Bureau", expecting: element("home.resume"))
        snap("F21-bureau-dossier-ouvert")

        XCUIDevice.shared.press(.home)
        let reminder = springboard.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS 'est resté ouvert sur votre bureau'")).firstMatch
        XCTAssertTrue(reminder.waitForExistence(timeout: 25), "Le rappel arrive")
        snap("F22-rappel")
        reminder.tap()
        wait(element("intro.resume"), 15, "Le rappel ouvre le dossier resté ouvert")
        snap("F23-dossier-depuis-le-rappel")
    }

    // MARK: - The map: a real, explorable map; places appear as the player learns about them

    func testInteractiveMap() {
        startCase()
        openApp("location")
        let map = wait(element("location.map"), 10, "carte interactive")
        sleep(2)
        snap("90-carte")
        XCTAssertTrue(element("map.pin.pl_levant").exists, "Le Levant (connu) est sur la carte")
        XCTAssertFalse(element("map.pin.pl_quai9").exists, "Le Quai 9 n'est pas encore connu")

        // Explore: zoom in, pan, zoom out, double tap.
        map.pinch(withScale: 2.2, velocity: 1.5)
        sleep(1)
        snap("91-carte-zoom")
        map.swipeLeft()
        map.pinch(withScale: 0.5, velocity: -1.5)
        map.doubleTap()
        sleep(1)
        snap("92-carte-exploree")

        // Alex's location history: the route through the port reveals the Quai 9.
        let track = element("track.t_me")
        scrollTo(track, maxSwipes: 4)
        tap(track, "historique d'Alex", expecting: element("location.map"))
        sleep(2)
        snap("93-trajet")
        XCTAssertTrue(element("map.pin.pl_quai9").exists, "Le trajet passe par le Quai 9 : il apparaît sur la carte")
    }

    // MARK: - Cases #002–#024: the opening (lock screen) and each case's own phone

    /// A conversation that only exists in that case's phone, and the case's title.
    private let newCases: [(id: String, title: String, conversation: String)] = [
        ("case_002", "PREMIER MÉTRO", "c_anais"),
        ("case_003", "APRÈS LA FÊTE", "c_family"),
        ("case_004", "90 SECONDES", "c_team"),
        ("case_005", "ROUTE DE NUIT", "c_redac"),
        ("case_006", "À L'HEURE PRÈS", "c_odile"),
        ("case_007", "LE DEUXIÈME STYLO", "c_choeur"),
        ("case_008", "SOUS LE MAQUILLAGE", "c_nageurs"),
        ("case_009", "UNE HEURE DE TROP", "c9_cabinet"),
        ("case_010", "C'EST MOI, MAMIE", "c10_colette"),
        ("case_011", "LE PLAN DE TABLE", "c11_guy"),
        ("case_012", "MODE TEMPÊTE", "c12_aita"),
        ("case_013", "QUATRE HORIZONTAL", "c13_eugenie"),
        ("case_014", "CHERS VOISINS", "c14_immeuble"),
        ("case_015", "RETOUR AU NID", "c15_oceane"),
        ("case_016", "LA CLÉ N° 2", "c16_zach"),
        ("case_017", "LA FEMME COUPÉE EN DEUX", "c17_theatre"),
        ("case_018", "EN LÉGER DIFFÉRÉ", "c18_papa"),
        ("case_019", "TRENTE-HUIT MÈTRES", "c19_agnes"),
        ("case_020", "LA VIRGULE", "c20_zelie"),
        ("case_021", "L'OMBRE DES FEUILLES", "c21_perrine"),
        ("case_022", "RUE DES LILAS", "c22_nina"),
        ("case_023", "NEUF HEURES, DEUX FOIS", "c23_jocelyne"),
        ("case_024", "LE DOSSIER BLEU", "c24_suzanne"),
    ]

    // Five parts: one Mac opens a case in about a minute.
    func testCases002To006OpenTheirOwnPhone() { openPhones(0..<5) }
    func testCases007To011OpenTheirOwnPhone() { openPhones(5..<10) }
    func testCases012To016OpenTheirOwnPhone() { openPhones(10..<15) }
    func testCases017To020OpenTheirOwnPhone() { openPhones(15..<19) }
    func testCases021To024OpenTheirOwnPhone() { openPhones(19..<23) }

    private func openPhones(_ range: Range<Int>) {
        app.launch()
        bureau(20, "Bureau")
        for (n, item) in newCases[range].enumerated() {
            openCaseFile(item.id)
            XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label ==[cd] %@", item.title)).firstMatch.exists, "Dossier de \(item.id)")
            sleep(1)
            snap("B\(n)0-\(item.id)-dossier")

            // The opening: the sealed bag, then the phone's lock screen, which waits for the player.
            tapWhenReady(element("intro.start"), "Ouvrir le téléphone \(item.id)")
            if n > 0 {
                // The previous case is still in progress (paused): starting this one asks first.
                wait(element("start.cancelReplace"), 5, "« Une autre enquête est en cours » (\(item.id))")
                if n == 1 { snap("B\(n)0b-\(item.id)-autre-enquete-en-cours") }
                tapWhenReady(element("start.confirmReplace"), "Commencer quand même \(item.id)")
            }
            let opening = wait(element("opening.view"), 8, "ouverture de \(item.id)")
            usleep(800_000)
            snap("B\(n)1-\(item.id)-ouverture")
            // A tap skips it (it also ends by itself).
            // By a place on the screen: an opening that has just ended has no element left to touch.
            if opening.exists { app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12)).tap() }
            wait(element("phone.timer"), 8, "téléphone de \(item.id)")
            XCTAssertTrue(secondsLeft() >= 8 * 60 - 6, "Le chrono démarre au déverrouillage (\(secondsLeft()) s)")
            dismissUrgentBanner()
            snap("B\(n)2-\(item.id)-accueil-telephone")
            openApp("messages")
            wait(element("conversation.\(item.conversation)"), 8, "conversation propre à \(item.id)")
            snap("B\(n)3-\(item.id)-messages")
            openApp("location")
            wait(element("location.map"), 10, "carte de \(item.id)")
            sleep(2)
            snap("B\(n)4-\(item.id)-carte")
            openApp("photos")
            wait(element("app.title"), 8, "Photos de \(item.id)")
            sleep(1)
            snap("B\(n)5-\(item.id)-galerie")
            app.swipeUp()
            sleep(1)
            snap("B\(n)6-\(item.id)-galerie-suite")
            openCarnet()
            element("notebook.tab.suspects").tap()
            sleep(1)
            snap("B\(n)7-\(item.id)-suspects")
            tap(element("notebook.close"), "Fermer le Carnet", expecting: element("phone.quit"))
            pauseInvestigation()
            wait(element("intro.resume"), 10, "reprise proposée pour \(item.id)")
            tap(element("intro.close"), "‹ Bureau", expecting: element("home.resume"))
        }
    }

    // MARK: - Two seized phones (1.1): the same call, two different times

    func testTwoPhones() {
        app.launch()
        bureau(20, "Bureau")
        openCaseFile("case_006")
        tapWhenReady(element("intro.start"), "Ouvrir le téléphone")
        wait(element("opening.view"), 8, "ouverture").tap()
        wait(element("phone.switch.dev_theo"), 10, "les deux téléphones")
        dismissUrgentBanner()
        XCTAssertTrue(element("phone.switch.dev_blanche").isSelected, "Le téléphone de Blanche d'abord")
        snap("90-deux-telephones-blanche")
        openApp("phone")
        wait(element("call.k_a_2231"), 8, "l'appel de 22 h 31")
        snap("91-appel-blanche")
        element("phone.home").tap()
        let theo = element("phone.switch.dev_theo")
        let inHand = NSPredicate(format: "selected == true")
        tapWhenReady(theo, "Téléphone de Théo")
        // A tap during the way back to the home screen can be swallowed: once more, with a picture of it.
        if XCTWaiter().wait(for: [expectation(for: inHand, evaluatedWith: theo)], timeout: 4) != .completed {
            snap("retry-telephone-de-theo")
            theo.tap()
        }
        XCTAssertEqual(XCTWaiter().wait(for: [expectation(for: inHand, evaluatedWith: theo)], timeout: 4), .completed,
                       "Le téléphone de Théo en main")
        sleep(1)
        snap("92-deux-telephones-theo")
        openApp("phone")
        wait(element("call.k_b_2151"), 8, "le même appel, à 21 h 51")
        XCTAssertFalse(element("call.k_a_2231").exists, "Les appels de Blanche restent dans son téléphone")
        snap("93-appel-theo")
    }

    // MARK: - A locked app: the code keypad, every key reachable above the dossier bar

    func testLockedNotesCode() {
        startCase()
        openApp("notes")
        let zero = wait(element("lock.key.0"), 5, "clavier du code de Notes")
        sleep(1)
        snap("95-notes-verrouillees")
        XCTAssertTrue(zero.isHittable, "La touche « 0 » doit être accessible (pas sous la barre du dossier)")

        // A wrong code costs time and keeps the app locked.
        dismissUrgentBanner()
        let before = secondsLeft()
        for key in ["0", "0", "0", "0"] { element("lock.key.\(key)").tap() }
        sleep(1)
        XCTAssertTrue(element("lock.key.1").exists, "Un mauvais code laisse Notes verrouillée")
        XCTAssertTrue(before - secondsLeft() >= 3, "Tenter un code coûte du temps")
        snap("96-mauvais-code")

        // Alex's birthday (JJMM): 1609.
        dismissUrgentBanner()
        for key in ["1", "6", "0", "9"] { element("lock.key.\(key)").tap() }
        XCTAssertTrue(element("lock.key.1").waitForNonExistence(timeout: 5), "Le bon code ouvre Notes")
        sleep(1)
        snap("97-notes-ouvertes")
    }

    // MARK: - Settings: relaxed time, replay the tutorial

    func testSettingsRelaxedTime() {
        app.launch()
        bureau(20, "Bureau")
        tap(element("tab.investigator"), "Enquêteur", expecting: element("profile.changeIdentity"))
        let settings = element("menu.settings")
        scrollTo(settings)
        tap(settings, "Paramètres", expecting: element("settings.relaxedTime"))
        sleep(1)
        snap("S0-parametres")
        // A SwiftUI toggle flips on its switch, not on its label.
        let relaxed = element("settings.relaxedTime")
        scrollTo(relaxed)
        let toggle = relaxed.switches.firstMatch
        (toggle.exists ? toggle : relaxed).coordinate(withNormalizedOffset: CGVector(dx: 0.93, dy: 0.5)).tap()
        usleep(500_000)
        XCTAssertEqual((toggle.exists ? toggle : relaxed).value as? String, "1", "« Temps détendu » activé")
        let replay = element("settings.replayTutorial")
        scrollTo(replay)
        replay.tap()
        sleep(1)
        snap("S1-parametres-modifies")
        // Support and privacy policy: their page really opens in Safari, then back to the game.
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        for page in ["support", "privacy"] {
            let link = element("settings.\(page)")
            scrollTo(link)
            link.tap()
            XCTAssertTrue(safari.wait(for: .runningForeground, timeout: 20), "Safari ne s'ouvre pas : \(page)")
            let text = page == "privacy" ? "ne collecte aucune donnée" : "akaitogamescontact"
            XCTAssertTrue(safari.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.waitForExistence(timeout: 30)
                          || safari.links.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.exists, "Page absente : \(page)")
            snap("S2-\(page)")
            app.activate()
            XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10), "Retour au jeu")
        }
        tap(element("settings.back"), "retour", expecting: element("tab.bureau"))
        tap(element("tab.bureau"), "Bureau", expecting: element("mode.investigations"))
        bureau()

        // « Temps détendu »: 08:00 becomes 12:00.
        openCaseFile()
        openPhone()
        let left = secondsLeft()
        XCTAssertTrue(left > 11 * 60 && left <= 12 * 60, "Temps détendu : 12:00 au lieu de 08:00 (\(left) s)")
        // « Revoir le tutoriel »: bubble 1 is back in #001.
        wait(element("coach.bubble.1"), 6, "bulle 1 après « Revoir le tutoriel »")
        snap("S2-temps-detendu-bulle")
        element("coach.close").tap()
        XCTAssertTrue(element("coach.bubble.1").waitForNonExistence(timeout: 3), "La bulle se ferme")
    }

    // MARK: - The confrontation: a piece laid down, back to the file once, the stamp on the report

    func testConfrontation() {
        startCase()
        openApp("messages")
        let alibi = element("message.m_emma_2230")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: alibi)
        file(alibi, "60-piece-pour-la-confrontation")

        concludeFromCarnet()
        choose(element("accuse.suspect.s_emma"))
        holdToConclude(confront: false)
        wait(element("confront.view"), 8, "la confrontation")
        XCTAssertTrue(element("confront.explain").exists, "Une phrase explique la confrontation")
        snap("61-confrontation-ouverture")
        tap(element("confront.continue"), "Continuer", expecting: element("confront.lay"))
        snap("62-confrontation-declaration")
        let piece = element("confront.piece.message:m_emma_2230")
        tap(element("confront.lay"), "Poser une pièce", expecting: piece)
        snap("63-confrontation-choix-piece")
        tap(piece, "la photo d'Emma", expecting: element("confront.slip"))
        snap("64-confrontation-reaction")
        for step in 2...3 {
            tap(element("confront.continue"), "Continuer (\(step))", expecting: element("confront.pass"))
            tap(element("confront.pass"), "Laisser passer (\(step))", expecting: element("confront.continue"))
        }
        tap(element("confront.continue"), "Continuer", expecting: element("confront.maintain"))
        snap("65-confrontation-decision")

        // Back to the file, once: the clock runs again and the pieces are kept.
        tap(element("confront.return"), "Revenir au dossier", expecting: element("phone.timer"))
        assertPieces(1)
        concludeFromCarnet()
        choose(element("accuse.suspect.s_emma"))
        holdToConclude(confront: false)
        wait(element("confront.view"), 8, "la seconde confrontation")
        tap(element("confront.continue"), "Continuer", expecting: element("confront.lay"))
        tap(element("confront.lay"), "Poser une pièce", expecting: piece)
        tap(piece, "la photo d'Emma", expecting: element("confront.slip"))
        for step in 2...3 {
            tap(element("confront.continue"), "Continuer (\(step))", expecting: element("confront.pass"))
            tap(element("confront.pass"), "Laisser passer (\(step))", expecting: element("confront.continue"))
        }
        tap(element("confront.continue"), "Continuer", expecting: element("confront.maintain"))
        XCTAssertFalse(element("confront.return").exists, "Un seul retour au dossier")
        element("confront.maintain").tap()
        readReport("66-rapport-apres-confrontation")
        let stamp = element("result.confrontation")
        scrollTo(stamp)
        XCTAssertTrue(stamp.label.lowercased().contains("aveux partiels"), "Le tampon de la confrontation (\(stamp.label))")
        snap("67-tampon-confrontation")
        scrollTo(element("result.epilogue"))
        snap("68-et-apres")
    }

    // MARK: - Time runs out, wrong conclusion, « Reprendre l'enquête », the solution

    // MARK: - The living phone (1.1)

    /// In the group chat of #001: the phone rings (and stops), a message arrives without moving the
    /// conversation, and shows when asked for.
    func testLivingPhone() {
        startCase()
        openApp("messages")
        tapWhenReady(element("conversation.c_group"), "groupe")
        let last = element("message.m_c_group_038")
        wait(last, 8, "dernier message")
        wait(element("phone.signal"), 90, "le téléphone sonne")
        snap("80-appel-entrant")
        XCTAssertTrue(element("phone.signal").waitForNonExistence(timeout: 15), "L'appel s'arrête")
        let before = last.frame
        wait(element("live.new"), 90, "un message est arrivé")
        XCTAssertEqual(last.frame.minY, before.minY, accuracy: 1, "La conversation n'a pas bougé")
        XCTAssertFalse(element("message.m_lv03").exists, "Il attend")
        snap("81-nouveau-message")
        element("live.new").tap()
        wait(element("message.m_lv03"), 6, "le message arrivé")
        sleep(1)
        snap("81b-message-arrive")
        XCTAssertLessThan(element("message.m_lv03").frame.maxY, element("phone.home").frame.maxY,
                          "Le message arrivé se lit en entier, au-dessus de la barre")
        // Someone starts writing, then gives up.
        wait(element("phone.signal"), 120, "quelqu'un écrit")
        snap("82-en-train-d-ecrire")
        XCTAssertTrue(element("phone.signal").waitForNonExistence(timeout: 15), "Il renonce")
    }

    // MARK: - « L'affaire du jour » (1.1)

    /// Three days in a row: a lie missed twice (explained), a code found, an order found at the second
    /// try; the days in a row are kept from one launch to the next.
    func testDailyChallenge() {
        app.launchArguments += ["-UITestSolved", "case_001", "-UITestDay", "0"]
        app.launch()
        bureau()
        openDailyTab()
        snap("70-bureau-affaire-du-jour")
        tap(element("daily.open"), "Ouvrir l'affaire du jour", expecting: element("daily.title"))
        snap("71-mensonge")
        XCTAssertFalse(element("daily.submit").isEnabled, "Rien à valider avant de choisir")
        for piece in ["a", "b"] {
            scrollTo(element("daily.piece.\(piece)"))
            element("daily.piece.\(piece)").tap()
            scrollToSubmit()
            element("daily.submit").tap()
            if piece == "a" {
                wait(element("daily.failure"), 4, "un essai restant")
                snap("72-mensonge-rate")
            }
        }
        wait(element("daily.explanation"), 6, "explication")
        sleep(1)
        snap("73-mensonge-explique")
        XCTAssertTrue(element("daily.share").exists, "Partage")
        element("daily.back").tap()
        wait(element("daily.open"), 8, "retour au Bureau, onglet Défi")

        nextDay(1)
        for digit in "1946".map(String.init) {
            scrollTo(element("daily.key.\(digit)"))
            element("daily.key.\(digit)").tap()
        }
        scrollToSubmit()
        snap("74-code")
        element("daily.submit").tap()
        wait(element("daily.explanation"), 6, "code trouvé")

        nextDay(2)
        order("bcdae")
        wait(element("daily.failure"), 4, "ordre faux")
        snap("75-chronologie")
        // Taken back from the fourth piece, then the right end.
        for piece in ["a", "e", "a"] {
            scrollTo(element("daily.piece.\(piece)"))
            element("daily.piece.\(piece)").tap()
        }
        scrollToSubmit()
        element("daily.submit").tap()
        wait(element("daily.solution"), 6, "ordre trouvé")
        sleep(1)
        snap("76-chronologie-trouvee")
        element("daily.back").tap()
        wait(element("daily.card"), 8, "retour au Bureau, onglet Défi")
        XCTAssertTrue(element("daily.card").label.contains("3 jours de suite"), "Série : \(element("daily.card").label)")
        snap("77-serie")

        // The days before the first one played are still there; playing one leaves the days in a row as they are.
        let late = element("daily.late.3")
        scrollTo(late)
        snap("78-jours-d-avant")
        XCTAssertFalse(element("daily.late.1").exists, "Un jour joué n'est plus proposé")
        tap(late, "un défi d'avant", expecting: element("daily.title"))
        snap("79-defi-rattrape")
        scrollTo(element("daily.piece.c"))
        element("daily.piece.c").tap()
        scrollToSubmit()
        element("daily.submit").tap()
        wait(element("daily.explanation"), 6, "défi rattrapé")
        tap(element("daily.share"), "Défier un ami", expecting: element("share.card"))
        sleep(1)
        snap("79b-defier-un-ami-defi")
        tap(element("share.close"), "Fermer", expecting: element("daily.back"))
        element("daily.back").tap()
        wait(element("daily.card"), 8, "retour au Bureau, onglet Défi")
        XCTAssertTrue(late.waitForNonExistence(timeout: 4), "Rattrapé : il quitte la liste")
        XCTAssertTrue(element("daily.card").label.contains("3 jours de suite"), "Série inchangée : \(element("daily.card").label)")
    }

    /// The game is left and opened again a day later (`-UITestDay`), its saves kept.
    private func nextDay(_ day: Int) {
        app.terminate()
        for (key, value) in [("-UITestReset", "NO"), ("-UITestDay", String(day))] {
            if let i = app.launchArguments.firstIndex(of: key) { app.launchArguments[i + 1] = value }
        }
        app.launch()
        openDailyTab()
        tap(element("daily.open"), "affaire du jour \(day)", expecting: element("daily.title"))
    }

    private func openDailyTab() {
        wait(element("mode.daily"), 20, "Bureau")
        if !element("daily.open").exists { tap(element("mode.daily"), "Défi", expecting: element("daily.open")) }
        scrollTo(element("daily.open"))
    }

    private func order(_ pieces: String) {
        for piece in pieces.map(String.init) {
            scrollTo(element("daily.piece.\(piece)"))
            element("daily.piece.\(piece)").tap()
        }
        scrollToSubmit()
        element("daily.submit").tap()
    }

    func testTimeUpWrongConclusionThenRetry() {
        app.launchArguments += ["-UITestDuration", "60"]
        startCase()
        openApp("messages")
        let alibi = element("message.m_emma_2230")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: alibi)
        file(alibi, "30-piece-avant-la-fin")

        // 00:00: the conclusion is forced, « TEMPS ÉCOULÉ », no way back.
        wait(element("accuse.timeUp"), 75, "« TEMPS ÉCOULÉ »")
        XCTAssertFalse(element("accuse.back").exists, "Pas de retour possible après la fin du chrono")
        snap("31-temps-ecoule")

        // A wrong conclusion: Lucas.
        choose(wait(element("accuse.suspect.s_lucas"), 10, "suspects"))
        holdToConclude()
        readReport("32-verification-non-resolu")
        sleep(1)
        snap("33-rapport-non-resolu")

        // « Reprendre l'enquête »: the timer full again, the pieces kept.
        let retry = element("result.retry")
        scrollTo(retry)
        tap(retry, "Reprendre l'enquête", expecting: element("phone.timer"))
        XCTAssertTrue(secondsLeft() >= 30, "Chrono plein à la reprise (\(secondsLeft()) s)")
        assertPieces(1)
        snap("34-reprise-apres-echec")

        // Second attempt, wrong again, then the solution on request.
        wait(element("accuse.timeUp"), 80, "« TEMPS ÉCOULÉ » (2e fois)")
        choose(wait(element("accuse.suspect.s_lucas"), 10, "suspects"))
        holdToConclude()
        readReport("35-verification-2")
        // « Consulter la solution » asks first (the attempt stops counting).
        let reveal = element("result.reveal")
        scrollTo(reveal)
        tap(reveal, "Consulter la solution", expecting: element("result.revealConfirm"))
        snap("36-confirmation-solution")
        element("result.revealConfirm").tap()
        XCTAssertTrue(reveal.waitForNonExistence(timeout: 8), "La solution s'affiche")
        XCTAssertFalse(element("result.retry").exists, "Après la solution, on classe le dossier : pas de reprise")
        wait(element("result.file"), 5, "« Classer le dossier » après la solution")
        sleep(2)
        snap("37-solution-revelee")
    }

    // MARK: - HISTOIRE: create the investigator, chapter 1, back to the office; the other modes and back

    /// Taps through a scene (lines, timed shots) until `target` appears. Pauses and cards end by
    /// themselves; a tap only completes or moves on a line.
    private func playScene(until target: XCUIElement, _ what: String, maxSteps: Int = 90) {
        for step in 0..<maxSteps {
            if target.waitForExistence(timeout: 0.6) { return }
            // The scene may end between the check and the tap: tap the screen, not the element.
            if element("story.scene").exists {
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45)).tap()
            }
            if step == 30 { snap("scene-\(what)") }
        }
        wait(target, 5, what)
    }

    /// First entry in HISTOIRE: the creator (4 steps, hold « Commencer ma carrière »), scene 01-01
    /// with a choice, the app quit in the middle of the scene and resumed at the same line, the new
    /// file, case #001 played on the phone, the report filed, back at the BEN (scene 01-02), the
    /// chapter's result, career and reward, scene 01-03 and « Mon bureau », then ENQUÊTES and ALIBI
    /// and back to HISTOIRE — the story is where it was.
    func testStoryFirstChapter() {
        app.launchArguments += ["-UITestDuration", "25"]
        app.launch()
        let storySegment = wait(element("mode.story"), 20, "Bureau (segment Histoire)")
        sleep(1)
        snap("H01-bureau-trois-modes")
        XCTAssertTrue(element("mode.investigations").exists && element("mode.alibi").exists, "Trois modes au Bureau")
        tap(storySegment, "Histoire", expecting: element("story.open"))
        sleep(1)
        snap("H01b-bureau-histoire")

        // h05 · creation.
        tap(element("story.open"), "Ouvrir l'histoire", expecting: element("creator.firstName"))
        tapWhenReady(element("creator.template.vincent"), "modèle Vincent Delmas")
        sleep(1)
        snap("H02-creation-identite")
        tap(element("creator.next"), "Suivant (identité)", expecting: element("creator.confirm"))
        sleep(1)
        snap("H05-dossier-enqueteur")
        let confirm = element("creator.confirm")
        confirm.press(forDuration: 1.8)
        if !element("story.scene").waitForExistence(timeout: 6) {
            snap("retry-commencer")
            if confirm.exists { confirm.press(forDuration: 2.2) }
        }
        wait(element("story.scene"), 15, "scène 01-01")
        sleep(2)
        snap("H06-scene-couloir")

        // S01-01 → office 312 → Lacaze's question.
        let answer = element("story.choice.c01_dutiful")
        playScene(until: answer, "question de Lacaze")
        snap("H07-choix-lacaze")

        // Quit in the middle of the scene: the same line, the same answers.
        app.terminate()
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReminders", "NO", "-UITestDuration", "25"]
        app.launch()
        tap(wait(element("mode.story"), 20, "Bureau après relance"), "Histoire", expecting: element("story.open"))
        tap(element("story.open"), "Ouvrir l'histoire", expecting: element("story.hub"))
        sleep(1)
        snap("H08-hub-reprise")
        tap(element("story.continue"), "Continuer", expecting: answer, timeout: 12)
        snap("H09-reprise-meme-replique")
        tapWhenReady(answer, "Je ferai le travail.")

        // The file on Lacaze's desk → the briefing → the phone.
        let open = element("story.caseFolder.open")
        playScene(until: open, "le dossier")
        sleep(1)
        snap("H10-nouveau-dossier")
        tap(open, "Ouvrir le dossier", expecting: element("intro.start"))
        sleep(1)
        snap("H11-briefing")
        openPhone()
        dismissUrgentBanner()
        snap("H12-telephone")

        // Time runs out; Emma; the report; filed → back to the BEN.
        wait(element("accuse.timeUp"), 40, "« TEMPS ÉCOULÉ »")
        choose(wait(element("accuse.suspect.s_emma"), 10, "suspects"))
        holdToConclude()
        readReport("H13-verification")
        let fileIt = element("result.file")
        scrollTo(fileIt)
        fileIt.tap()
        wait(element("story.scene"), 15, "retour au BEN (S01-02)")
        sleep(2)
        snap("H14-retour-ben")

        // S01-02: the card, one answer, the end of the chapter.
        let thanks = element("story.choice.c01_thanks")
        playScene(until: thanks, "la carte BEN")
        snap("H15-carte-ben")
        tapWhenReady(thanks, "Merci, commandant.")
        let fileChapter = element("story.result.file")
        playScene(until: fileChapter, "fin du chapitre")
        sleep(1)
        snap("H16-fin-du-chapitre")
        tap(fileChapter, "Classer le chapitre", expecting: element("story.progress.continue"), timeout: 8)
        sleep(1)
        snap("H17-etat-de-service")
        tap(element("story.progress.continue"), "Continuer", expecting: element("story.reward.later"), timeout: 10)
        sleep(1)
        snap("H18-recompense")
        tapWhenReady(element("story.reward.later"), "Plus tard")

        // S01-03 → « Mon bureau ».
        playScene(until: element("story.office.view"), "mon bureau")
        sleep(2)
        snap("H19-mon-bureau")
        tap(element("story.office.back"), "Retour", expecting: element("story.hub"), timeout: 10)
        sleep(1)
        snap("H20-hub-apres-chapitre")

        // ENQUÊTES, ALIBI, then back to HISTOIRE: the story is where it was.
        tap(element("story.back"), "‹ Bureau", expecting: element("mode.investigations"))
        bureau(10, "ENQUÊTES")
        snap("H21-enquetes")
        tap(element("mode.alibi"), "Alibi", expecting: element("alibi.title"))
        tap(element("mode.story"), "Histoire", expecting: element("story.open"))
        tap(element("story.open"), "Ouvrir l'histoire", expecting: element("story.hub"))
        sleep(1)
        snap("H22-retour-histoire")
        tap(element("story.office"), "Mon bureau", expecting: element("story.office.back"), timeout: 8)
        sleep(2)
        snap("H23-bureau-depuis-hub")
    }

    /// The path of the 1.1.1: #001 already solved in ENQUÊTES, then its chapter. The briefing's back
    /// link returns to the case folder (it left a black screen), and the report already filed counts:
    /// the story goes on without playing the case again.
    func testStoryWithACaseAlreadySolved() {
        app.launchArguments += ["-UITestSolved", "case_001"]
        app.launch()
        tap(wait(element("mode.story"), 20, "Bureau (segment Histoire)"), "Histoire", expecting: element("story.open"))
        tap(element("story.open"), "Ouvrir l'histoire", expecting: element("creator.firstName"))
        tapWhenReady(element("creator.template.vincent"), "modèle Vincent Delmas")
        tap(element("creator.next"), "Suivant (identité)", expecting: element("creator.confirm"))
        let confirm = element("creator.confirm")
        confirm.press(forDuration: 1.8)
        if !element("story.scene").waitForExistence(timeout: 6), confirm.exists { confirm.press(forDuration: 2.2) }
        wait(element("story.scene"), 15, "scène 01-01")
        snap("S1-silence-avec-indication")
        let answer = element("story.choice.c01_dutiful")
        playScene(until: answer, "question de Lacaze")
        sleep(1)
        snap("S2-choix")
        tapWhenReady(answer, "Je ferai le travail.")
        let useReport = element("story.caseFolder.useReport")
        playScene(until: useReport, "le dossier déjà résolu")
        sleep(1)
        snap("S3-dossier-deja-resolu")

        // The case again, then back from its briefing: the folder, never a black screen.
        tap(element("story.caseFolder.open"), "Rejouer l'enquête", expecting: element("intro.start"))
        tap(element("intro.close"), "‹ Histoire", expecting: useReport)
        sleep(1)
        snap("S4-retour-du-briefing")

        // Back to the hub and to the folder again.
        tap(element("story.caseFolder.back"), "‹", expecting: element("story.continue"))
        tap(element("story.continue"), "Continuer", expecting: useReport)
        tap(useReport, "Continuer l'histoire", expecting: element("story.scene"), timeout: 15)
        playScene(until: element("story.choice.c01_thanks"), "la carte BEN")
        sleep(1)
        snap("S5-la-carte")
    }

    // MARK: - Pictures

    /// The pictures of case #001 as the player meets them: the case file, the gallery, a conversation,
    /// a photo opened, the filed piece, the suspects of the Carnet.
    func testPicturesOfTheFirstCase() {
        startCase()
        openApp("contacts")
        sleep(1)
        snap("P1-contacts")
        openApp("photos")
        wait(element("app.title"), 5, "Photos")
        sleep(1)
        snap("P2-galerie")
        for (id, shot) in [("p_karim_desk", "P3-comptoir"), ("p_parking", "P4-parking"), ("p_emma_couch", "P5-chambre")] {
            let photo = element("photo.\(id)")
            scrollTo(photo)
            tap(photo, id, expecting: element("photo.analyze"))
            sleep(1)
            snap(shot)
            openApp("photos")
        }
        openApp("messages")
        tap(element("conversation.c_group"), "groupe", expecting: element("message.m_c_group_033"))
        scrollTo(element("message.m_c_group_033"))
        sleep(1)
        snap("P6-conversation")
        file(element("message.m_c_group_033"), "P7-versement")
        openCarnet()
        sleep(1)
        snap("P8-carnet-pieces")
        element("notebook.tab.suspects").tap()
        sleep(1)
        snap("P9-carnet-suspects")
    }

    // MARK: - Voice messages and the victim's relative

    /// A voice message costs time once and shows its transcript; then the relative writes, and a
    /// filed piece answers the first question.
    func testVoiceMessageAndRelative() {
        startCase()
        openApp("messages")
        tap(element("conversation.c_maman"), "conversation Maman", expecting: element("voice.m_c_maman_voice"))
        let transcript = element("voice.transcript.m_c_maman_voice")
        XCTAssertFalse(transcript.exists, "La transcription se paie d'abord")
        sleep(1)
        snap("V1-vocal")
        tap(element("voice.m_c_maman_voice"), "Écouter", expecting: transcript)
        XCTAssertTrue(transcript.label.hasPrefix("Alex, c'est maman."))
        snap("V2-vocal-transcription")

        openApp("messages")
        // Lucas has just written: Inès's row is now one lower, under the kraft edge on this iPhone.
        let ines = wait(element("conversation.c_ines"), 10, "conversation Inès")
        for _ in 0..<4 where ines.frame.midY > element("phone.carnet").frame.minY - 30 {
            app.swipeUp(velocity: .slow)
            sleep(1)
        }
        tap(ines, "conversation Inès", expecting: element("message.m_c_ines_003"))
        file(element("message.m_c_ines_003"), "V3-verser")
        wait(element("phone.relative"), 60, "le proche écrit")
        dismissUrgentBanner()
        snap("V4-proche-ecrit")
        tap(element("phone.relative"), "messages du proche", expecting: element("relative.answer"))
        sleep(1)
        snap("V5-proche-question")
        // Two questions left aside: the third one is answered by Alex's words to Inès.
        element("relative.skip").tap()
        element("relative.skip").tap()
        let piece = element("relative.piece.message:m_c_ines_003")
        tap(element("relative.answer"), "Répondre avec une pièce", expecting: piece)
        snap("V6-proche-choisir")
        piece.tap()
        wait(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'beaucoup de boulot'")).firstMatch, 5, "réaction du proche")
        sleep(1)
        snap("V7-proche-reaction")
        tap(element("relative.close"), "Téléphone", expecting: element("phone.timer"))
        XCTAssertTrue(element("phone.carnet").isHittable)
    }

    // MARK: - ALIBI mode

    /// Bureau → ALIBI → « Le dîner » → the phone → file a call → Carnet (« Contredit », no suspect
    /// to pick) → « Son alibi est-il fiable ? » → hold « Alibi contredit » → verification → report.
    /// First of the series: a cold Mac can time out on this launch (« background assertion »); played alone, it tells.
    func testAlibiModeFirstCheck() {
        app.launch()
        let card = wait(element("mode.alibi"), 20, "Bureau (ALIBI)")
        sleep(1)
        snap("A0-bureau-carte-alibi")
        tap(card, "Alibi", expecting: element("alibi.title"))
        sleep(1)
        snap("A1-alibi-liste")
        tap(element("alibi.start"), "Commencer", expecting: element("alibi.claim"))
        sleep(1)
        snap("A2-alibi-dossier")

        tapWhenReady(element("alibi.briefingStart"), "Commencer la vérification")
        wait(element("phone.timer"), 15, "le téléphone de la vérification")
        XCTAssertTrue(secondsLeft() <= 5 * 60 && secondsLeft() > 4 * 60, "Une vérification dure 5 min (\(secondsLeft()) s)")
        dismissUrgentBanner()
        snap("A3-alibi-telephone")

        // A call of the evening, filed.
        openApp("phone")
        let call = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "call.")).firstMatch
        wait(call, 5, "journal d'appels")
        file(call, "A4-alibi-verser")
        assertPieces(1)

        // Carnet: the statement is in sight; one tap says what the piece does (one person, no chip).
        openCarnet()
        wait(element("notebook.goal"), 5, "rappel de la déclaration")
        snap("A5-alibi-carnet")
        tapWhenReady(element("notebook.accuses.1"), "Contredit")
        element("notebook.tab.suspects").tap()
        wait(element("notebook.claim"), 5, "onglet Déclaration")
        snap("A6-alibi-declaration")

        // Verdict.
        element("notebook.tab.pieces").tap()
        tapWhenReady(element("notebook.accuse"), "Conclure")
        wait(element("alibi.question"), 8, "« Son alibi est-il fiable ? »")
        snap("A7-alibi-verdict")
        tapWhenReady(element("alibi.answer.contradicted"), "Alibi contredit")
        holdToConclude()
        readReport("A8-alibi-verification")
        sleep(1)
        snap("A9-alibi-rapport")
        let fileIt = element("result.file")
        scrollTo(fileIt)
        fileIt.tap()
        wait(element("alibi.title"), 10, "retour à la liste ALIBI")
        snap("A10-alibi-liste-apres")
    }

    // MARK: - Scrolling starts anywhere (a swipe that begins on a row or a photo scrolls the page)

    /// Swipes that start ON an element (photo, conversation, message, call, contact) move the page:
    /// the long press « Verser au dossier » must never capture a scroll.
    func testScrollStartsOnItems() {
        startCase()
        dismissUrgentBanner()
        func first(_ prefix: String) -> XCUIElement {
            app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix)).firstMatch
        }
        func assertScrolls(_ prefix: String, _ what: String, up: Bool = true) {
            let item = wait(first(prefix), 6, what)
            let before = item.frame.minY
            if up { item.swipeUp(velocity: .slow) } else { item.swipeDown(velocity: .slow) }
            sleep(1)
            let moved = !item.exists || abs(item.frame.minY - before) > 40
            XCTAssertTrue(moved, "Glisser en partant de \(what) ne fait pas défiler la page")
            XCTAssertFalse(element("filing.confirm").exists, "Un glissement a ouvert « Verser au dossier » (\(what))")
        }
        openApp("photos")
        assertScrolls("photo.p_", "une photo de la galerie")
        snap("S1-photos-defilent")
        // Emma's conversation (33 messages, on the first screen of Messages): a swipe down that starts on
        // the last visible message scrolls back.
        openApp("messages")
        tap(element("conversation.c_emma"), "conversation Emma", expecting: first("message."))
        let messages = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "message."))
        // By its name: its rank changes as the lazy list drops the rows that leave the screen.
        let last = element(messages.element(boundBy: max(0, messages.count - 1)).identifier)
        sleep(1)
        snap("S2-conversation-ouverte")
        XCTAssertTrue(last.isHittable, "Le dernier message est visible à l'ouverture")
        let before = last.frame.minY
        last.swipeDown(velocity: .slow)
        sleep(1)
        snap("S2-apres-glissement")
        // Scrolled off the screen, a row of a lazy list may keep its old frame: it can no longer be touched.
        XCTAssertTrue(!last.exists || !last.isHittable || abs(last.frame.minY - before) > 40, "Glisser en partant d'un message ne fait pas défiler la conversation")
        XCTAssertFalse(element("filing.confirm").exists, "Un glissement a ouvert « Verser au dossier » (message)")
        snap("S2-messages-defilent")
        openApp("phone")
        assertScrolls("call.", "une ligne du journal d'appels")
        snap("S3-appels-defilent")
        openApp("contacts")
        assertScrolls("contact.", "un contact")
        snap("S4-contacts-defilent")
    }
}
