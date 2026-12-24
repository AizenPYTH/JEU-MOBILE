import XCTest

/// Plays short scenes of the real game, at a human pace, while the simulator's screen is recorded
/// (.github/workflows/film.yml). Only for the promotional videos: this file lives on the `videos/film`
/// branch, never in a release, and nothing of the game changes. No culprit, no solution on screen.
///
/// Every touch is written with its time and place in /tmp/film/<scene>.events, to draw it afterwards.
final class FilmTests: XCTestCase {
    private var app: XCUIApplication!
    private var scene = ""

    override func setUp() {
        continueAfterFailure = true
        app = XCUIApplication()
    }

    // MARK: - The log

    private func log(_ words: String) {
        let line = String(format: "%.3f %@\n", Date().timeIntervalSince1970, words)
        print("FILM \(scene) \(line)", terminator: "")
        let path = "/tmp/film/\(scene).events"
        if !FileManager.default.fileExists(atPath: path) { FileManager.default.createFile(atPath: path, contents: nil) }
        if let file = FileHandle(forWritingAtPath: path) {
            file.seekToEndOfFile()
            file.write(Data(line.utf8))
            try? file.close()
        }
    }

    // MARK: - Launch

    private let french = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestFirstLaunch", "skip"]

    /// A clean start in one launch, then the game as a player has it (words typed one by one, slips that
    /// leave by themselves), without iOS' question about reminders.
    private func start(_ name: String, _ extra: [String] = []) {
        scene = name
        app.launchArguments = french + ["-UITestReset", "YES", "-UITestSolved", "case_001"] + extra
        app.launch()
        XCTAssertTrue(element("mode.investigations").waitForExistence(timeout: 60), "Bureau")
        app.terminate()
        app.launchArguments = french + ["-conclude.reminders", "<false/>", "-UITestDuration", "1800"] + extra
        app.launch()
        XCTAssertTrue(element("mode.investigations").waitForExistence(timeout: 60), "Bureau")
        sleep(2)
        log("start")
    }

    // MARK: - Gestures

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    @discardableResult
    private func see(_ id: String, _ timeout: TimeInterval = 10) -> Bool {
        let there = element(id).waitForExistence(timeout: timeout)
        if there { log("see \(id) \(frame(element(id)))") }
        XCTAssertTrue(there, "Missing: \(id)")
        return there
    }

    private func frame(_ e: XCUIElement) -> String {
        let f = e.frame
        return String(format: "%.1f %.1f %.1f %.1f", f.minX, f.minY, f.width, f.height)
    }

    private func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y))
    }

    /// Waits for the element to stand still, then touches it, a little off its centre as a thumb does.
    private func touch(_ id: String, dx: CGFloat = 0.54, dy: CGFloat = 0.52, press: TimeInterval = 0) {
        let e = element(id)
        guard e.waitForExistence(timeout: 15) else { return XCTFail("Missing: \(id)") }
        var last = CGRect.null
        for _ in 0..<14 {
            let now = e.frame
            if now == last && !now.isEmpty { break }
            last = now
            usleep(250_000)
        }
        let x = last.minX + last.width * dx, y = last.minY + last.height * dy
        log(String(format: "touch %@ %.1f %.1f %.2f", id, x, y, press))
        if press > 0 { point(x, y).press(forDuration: press) } else { point(x, y).tap() }
        log("touched \(id)")
    }

    /// A slow scroll, without a throw at the end: the finger stops before it leaves.
    private func drag(_ x: CGFloat, from y0: CGFloat, to y1: CGFloat, speed: CGFloat) {
        log(String(format: "drag %.1f %.1f %.1f %.1f", x, y0, y1, speed))
        point(x, y0).press(forDuration: 0.05, thenDragTo: point(x, y1),
                           withVelocity: XCUIGestureVelocity(rawValue: speed), thenHoldForDuration: 0.4)
        log("dragged")
    }

    /// An urgent notification stays over the phone until it is closed: a touch beside it closes it.
    private func closeUrgent() {
        for _ in 0..<3 where element("banner.open").exists {
            log("urgent")
            point(200, 610).tap()
            sleep(2)
        }
    }

    private func openCase(_ id: String) {
        touch("mode.investigations")
        sleep(1)
        let row = element("case.\(id)")
        if !row.waitForExistence(timeout: 3) {
            if element("home.start").exists && id == "case_002" { touch("home.start") } else { touch("menu.cases") }
        }
        if !element("intro.start").waitForExistence(timeout: 4) {
            for _ in 0..<10 where !(row.exists && row.isHittable) { app.swipeUp(velocity: .slow) }
            touch("case.\(id)")
        }
        sleep(1)
        touch("intro.start")
        XCTAssertTrue(element("phone.timer").waitForExistence(timeout: 25), "Téléphone")
        log("phone")
        sleep(1)
    }

    private func openMessages(_ conversation: String) {
        touch("app.messages")
        if !element("app.title").waitForExistence(timeout: 5) { touch("app.messages") }
        let row = element("conversation.\(conversation)")
        _ = row.waitForExistence(timeout: 5)
        for _ in 0..<6 where row.exists && row.frame.maxY > app.frame.height - 130 {
            drag(200, from: 620, to: 430, speed: 260)
        }
        sleep(1)
        touch("conversation.\(conversation)")
        sleep(2)
    }

    private func frames(_ prefix: String) {
        for e in app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix)).allElementsBoundByIndex {
            // A bubble that has just left the screen gives nothing, and the scene goes on.
            guard let here = try? e.snapshot() else { continue }
            log(String(format: "frame %@ %.1f %.1f %.1f %.1f", here.identifier, here.frame.minX, here.frame.minY, here.frame.width, here.frame.height))
        }
    }

    // MARK: - A. Le mensonge

    func testMensonge() {
        start("mensonge", ["-UITestDay", "56"])
        touch("mode.daily")
        sleep(1)
        touch("daily.open")
        guard see("daily.title") else { return }
        sleep(3)
        frames("daily.")
        drag(330, from: 640, to: 500, speed: 70)
        sleep(1)
        frames("daily.")
        drag(330, from: 640, to: 500, speed: 70)
        sleep(1)
        frames("daily.")
        touch("daily.piece.d", dx: 0.6, dy: 0.6)
        sleep(2)
        let submit = element("daily.submit")
        for _ in 0..<4 where submit.frame.maxY > app.frame.height - 40 { drag(330, from: 640, to: 480, speed: 120) }
        sleep(1)
        frames("daily.")
        touch("daily.submit")
        see("daily.failure")
        sleep(3)
        frames("daily.")
        log("end")
    }

    // MARK: - B. Les SMS

    func testSarah() {
        start("sarah")
        openCase("case_001")
        openMessages("c_sarah")
        see("message.m_c_sarah_017")
        frames("message.")
        for _ in 0..<5 where element("message.m_sarah_0907").frame.minY < 190 { drag(200, from: 330, to: 560, speed: 170) }
        sleep(2)
        frames("message.")
        for _ in 0..<5 { drag(200, from: 600, to: 420, speed: 90) }
        sleep(3)
        frames("message.")
        log("end")
    }

    /// Live: Karim writes, then « est en train d'écrire… », then nothing.
    func testKarim() {
        start("karim")
        openCase("case_001")
        openMessages("c_karim")
        frames("message.")
        for _ in 0..<130 {
            if element("live.new").exists { break }
            sleep(2)
        }
        sleep(1)
        touch("live.new")
        see("message.m_lv04")
        frames("message.")
        sleep(48)
        log("end")
    }

    // MARK: - C. Fais-le craquer

    func testCraquer() {
        start("craquer")
        openCase("case_002")
        openMessages("c_bastien")
        let night = "message.m_bastien_0216"
        see(night)
        _ = element("banner.open").waitForExistence(timeout: 12)
        closeUrgent()
        for _ in 0..<4 where element(night).frame.midY < 330 { drag(200, from: 380, to: 520, speed: 120) }
        sleep(1)
        closeUrgent()
        touch(night, dx: 0.4, dy: 0.5, press: 0.9)
        if !element("filing.confirm").waitForExistence(timeout: 3), element("phone.bar").exists {
            log("filed? \(element("phone.bar").label)")
            // The other way: a touch on the message, then on « Verser au dossier ».
            if element("evidence.file").waitForExistence(timeout: 2) { touch("evidence.file") }
        }
        // The sheet stamps the piece and closes by itself.
        sleep(8)
        if element("filing.confirm").exists { point(300, 445).tap(); sleep(2) }
        closeUrgent()
        touch("phone.carnet")
        sleep(1)
        touch("notebook.accuse")
        if element("notebook.concludeAnyway").waitForExistence(timeout: 3) { touch("notebook.concludeAnyway") }
        see("accuse.title")
        let him = element("accuse.suspect.s_bastien")
        for _ in 0..<8 where !(him.exists && him.isHittable) { drag(200, from: 600, to: 420, speed: 260) }
        touch("accuse.suspect.s_bastien")
        sleep(1)
        touch("accuse.hold", press: 2.4)
        guard see("confront.view", 15) else { return }
        frames("confront.")
        sleep(6)
        touch("confront.continue")
        if !element("confront.lay").waitForExistence(timeout: 5) { touch("confront.continue") }
        see("confront.lay")
        sleep(5)
        frames("confront.")
        touch("confront.lay")
        sleep(3)
        frames("confront.")
        frames("evidence.")
        touch("confront.piece.message:m_bastien_0216")
        see("confront.slip")
        frames("confront.")
        sleep(5)
        log("end")
    }

    // MARK: - Second series

    /// The challenge of a day, read from top to bottom, nothing answered.
    private func lie(_ name: String, _ day: Int) {
        start(name, ["-UITestDay", "\(day)"])
        touch("mode.daily")
        sleep(1)
        touch("daily.open")
        guard see("daily.title") else { return }
        sleep(3)
        frames("daily.")
        let submit = element("daily.submit")
        for _ in 0..<5 where !(submit.exists && submit.frame.maxY < app.frame.height - 40) {
            drag(330, from: 640, to: 480, speed: 120)
            sleep(2)
            frames("daily.")
        }
        sleep(1)
        log("end")
    }

    func testNeige() { lie("neige", 5) }
    func testHeure() { lie("heure", 6) }
    func testMiroir() { lie("miroir", 61) }
    func testGlacons() { lie("glacons", 47) }
    func testCarnet() { lie("carnet", 32) }
    func testRome() { lie("rome", 46) }
    func testEtage() { lie("etage", 4) }
    func testMontreal() { lie("montreal", 19) }
    func testGateau() { lie("gateau", 8) }
    func testViolon() { lie("violon", 33) }
    func testDentiste() { lie("dentiste", 38) }
    func testMaison() { lie("maison", 52) }

    /// A conversation, from its end up to one message, then slowly down again.
    private func talk(_ name: String, _ id: String, _ conversation: String, last: String, first: String) {
        start(name)
        openCase(id)
        openMessages(conversation)
        see("message.\(last)")
        _ = element("banner.open").waitForExistence(timeout: 8)
        closeUrgent()
        frames("message.")
        for _ in 0..<14 where !(element("message.\(first)").exists && element("message.\(first)").frame.minY > 190) {
            closeUrgent()
            drag(200, from: 330, to: 590, speed: 220)
            sleep(2)
            frames("message.")
        }
        log("top")
        for _ in 0..<14 where !(element("message.\(last)").exists && element("message.\(last)").frame.maxY < 740) {
            closeUrgent()
            drag(200, from: 620, to: 400, speed: 110)
            sleep(1)
            frames("message.")
        }
        sleep(3)
        log("end")
    }

    func testTheo() { talk("theo", "case_006", "c_theo", last: "m_theo_020", first: "m_theo_009") }
    func testRaphael() { talk("raphael", "case_002", "c_raphael", last: "m_raphael_013", first: "m_raphael_000") }
    func testKevin() { talk("kevin", "case_008", "c_kevin", last: "m_kevin_urgences", first: "m_kev_echarpe") }
    func testAnais() { talk("anais", "case_002", "c_anais", last: "m_anais_052", first: "m_anais_0212") }
    func testRolande() { talk("rolande", "case_008", "c_rolande", last: "m_rolande_005", first: "m_rolande_001") }
    func testVictor() { talk("victor", "case_004", "c_team", last: "m_team_042", first: "m_team_victor_joke") }

    /// A voice message, played in the game.
    private func voice(_ name: String, _ id: String, _ conversation: String, _ message: String) {
        start(name)
        openCase(id)
        openMessages(conversation)
        _ = element("banner.open").waitForExistence(timeout: 8)
        closeUrgent()
        see("voice.\(message)")
        frames("message.")
        touch("voice.\(message)")
        sleep(17)
        frames("message.")
        frames("voice.")
        log("end")
    }

    func testMaman() { voice("maman", "case_001", "c_maman", "m_c_maman_voice") }
    func testPapa() { voice("papa", "case_002", "c_papa", "m_papa_voice") }
    func testMaeva() { voice("maeva", "case_007", "c_maeva", "m_maeva_voice") }

    /// A suspect says something, the piece that contradicts it falls.
    private func crack(_ name: String, _ id: String, _ conversation: String, _ message: String, _ suspect: String) {
        start(name)
        openCase(id)
        openMessages(conversation)
        _ = element("banner.open").waitForExistence(timeout: 12)
        closeUrgent()
        let piece = "message.\(message)"
        for _ in 0..<12 where !(element(piece).exists && element(piece).frame.midY > 330) { drag(200, from: 380, to: 560, speed: 160) }
        sleep(1)
        closeUrgent()
        frames("message.")
        touch(piece, dx: 0.4, dy: 0.5, press: 0.9)
        // The sheet stamps the piece and closes by itself.
        sleep(8)
        if element("filing.confirm").exists { point(300, 445).tap(); sleep(2) }
        closeUrgent()
        touch("phone.carnet")
        sleep(1)
        touch("notebook.accuse")
        if element("notebook.concludeAnyway").waitForExistence(timeout: 3) { touch("notebook.concludeAnyway") }
        see("accuse.title")
        let him = element("accuse.suspect.\(suspect)")
        for _ in 0..<8 where !(him.exists && him.isHittable) { drag(200, from: 600, to: 420, speed: 260) }
        touch("accuse.suspect.\(suspect)")
        sleep(1)
        touch("accuse.hold", press: 2.4)
        guard see("confront.view", 15) else { return }
        frames("confront.")
        sleep(6)
        touch("confront.continue")
        if !element("confront.lay").waitForExistence(timeout: 5) { touch("confront.continue") }
        see("confront.lay")
        sleep(6)
        frames("confront.")
        touch("confront.lay")
        sleep(3)
        frames("confront.")
        touch("confront.piece.message:\(message)")
        see("confront.slip")
        frames("confront.")
        sleep(5)
        log("end")
    }

    func testCraquerKarim() { crack("craquerkarim", "case_001", "c_karim", "m_karim_0910", "s_karim") }
    func testCraquerRaphael() { crack("craquerraphael", "case_002", "c_raphael", "m_raphael_008", "s_raphael") }
}
