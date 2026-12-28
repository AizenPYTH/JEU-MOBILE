import XCTest

/// Someone who touches everything: a seeded walk through the game, from several starting points,
/// looking for the two things no player should meet — a crash, and a screen with nothing to read or
/// to touch. Not part of the usual series: « [only testWanderStory] » in a commit message plays one.
/// A failure gives the last touches; each new screen keeps a picture.
final class WanderTests: XCTestCase {
    private var app: XCUIApplication!

    private struct Target {
        let id: String
        let label: String
        let frame: CGRect
        var key: String { id.isEmpty ? label : id }
    }

    private struct Screen {
        var targets: [Target] = []
        var texts: [String] = []
        /// What makes two screens the same one for the pictures.
        var signature: String { Set(targets.map(\.id)).sorted().prefix(6).joined(separator: "|") }
    }

    private struct Dice: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            let x = state ^ (state >> 33)
            return x &* 0xff51afd7ed558ccd
        }
    }

    /// Never touched: what leaves the game or erases the progress being explored.
    private static let avoided = ["share", "review", "privacy", "support", "contact.mail", "website", "reset", "legal"]

    private func start(_ arguments: [String]) {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR", "-UITestReset", "YES"] + arguments
        app.launch()
        _ = app.buttons.firstMatch.waitForExistence(timeout: 30)
    }

    private func look() -> Screen? {
        guard let root = try? app.snapshot() else { return nil }
        let bounds = root.frame
        var screen = Screen()
        var pending: [any XCUIElementSnapshot] = [root]
        while let node = pending.popLast() {
            pending.append(contentsOf: node.children)
            let f = node.frame
            guard f.width > 4, f.height > 4, bounds.intersects(f) else { continue }
            switch node.elementType {
            case .button, .switch, .cell, .link:
                guard node.isEnabled, f.midY > 50, f.midY < bounds.height - 12, f.midX > 0, f.midX < bounds.width else { continue }
                screen.targets.append(Target(id: node.identifier, label: node.label, frame: f))
            case .staticText:
                if !node.label.isEmpty { screen.texts.append(node.label) }
            default:
                break
            }
        }
        return screen
    }

    private func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func wander(seed: UInt64, seconds: TimeInterval, _ name: String) {
        var dice = Dice(state: seed)
        var seen: [String: Int] = [:]
        var pictures: Set<String> = []
        var trail: [String] = []
        let end = Date().addingTimeInterval(seconds)
        var steps = 0
        while Date() < end {
            steps += 1
            if app.state != .runningForeground {
                XCTAssertNotEqual(app.state, .notRunning, "Le jeu s'est arrêté après : \(trail.suffix(8).joined(separator: " → "))")
                app.activate()
                continue
            }
            var screen = look()
            // A transition may be empty for a moment; a screen may not.
            var tries = 0
            while tries < 8, screen.map({ $0.targets.isEmpty && $0.texts.isEmpty }) ?? true {
                usleep(1_000_000)
                screen = look()
                tries += 1
            }
            guard let screen, !(screen.targets.isEmpty && screen.texts.isEmpty) else {
                snap("ecran-vide")
                XCTFail("Écran vide après : \(trail.suffix(8).joined(separator: " → "))")
                return
            }
            if pictures.count < 60, pictures.insert(screen.signature).inserted { snap("\(name)-\(String(format: "%02d", pictures.count))") }
            let targets = screen.targets.filter { t in !Self.avoided.contains { t.id.lowercased().contains($0) } && !t.label.hasPrefix("Partager") }
            let roll = Int.random(in: 0..<100, using: &dice)
            if targets.isEmpty || roll < 12 {
                // The middle of the screen (a scene, a card), or further down the page.
                if targets.isEmpty || roll < 4 {
                    app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
                    trail.append("milieu")
                } else {
                    app.swipeUp(velocity: .fast)
                    trail.append("défiler")
                }
                continue
            }
            // Mostly what was touched the least.
            let least = targets.map { seen[$0.key, default: 0] }.min() ?? 0
            let choice = roll < 80 ? targets.filter { seen[$0.key, default: 0] == least } : targets
            guard let target = choice.randomElement(using: &dice) else { continue }
            seen[target.key, default: 0] += 1
            trail.append(target.key.isEmpty ? "?" : String(target.key.prefix(40)))
            let point = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: target.frame.midX, dy: target.frame.midY))
            // Held buttons (conclude, sign, erase) need a held finger.
            let hold = target.id.contains("hold") || target.id.contains("confirm") || target.id.contains("conclude") || roll % 17 == 0
            if hold { point.press(forDuration: 1.9) } else { point.tap() }
            usleep(350_000)
        }
        print("WANDER \(name): \(steps) touches, \(pictures.count) écrans, \(seen.count) éléments")
        snap("\(name)-fin")
    }

    func testWanderNewPlayer() {
        start(["-UITestFirstLaunch", "show", "-UITestDuration", "150"])
        wander(seed: 11, seconds: 330, "nouveau")
    }

    func testWanderInvestigations() {
        start(["-UITestFirstLaunch", "skip", "-UITestSolved", "case_001,case_002", "-UITestDuration", "120"])
        wander(seed: 23, seconds: 330, "enquetes")
    }

    func testWanderAllSolved() {
        start(["-UITestFirstLaunch", "skip", "-UITestDuration", "60", "-UITestSolved",
               "case_001,case_002,case_003,case_004,case_005,case_006,case_007,case_008,case_009,case_010,case_011,case_012,case_013,case_014"])
        wander(seed: 37, seconds: 330, "tout-resolu")
    }

    func testWanderAlibi() {
        start(["-UITestFirstLaunch", "skip", "-UITestSolved", "case_001", "-UITestDuration", "90"])
        app.buttons["mode.alibi"].firstMatch.tap()
        wander(seed: 41, seconds: 300, "alibi")
    }

    func testWanderStory() {
        start(["-UITestFirstLaunch", "skip", "-UITestSolved", "case_001", "-UITestDuration", "60"])
        app.descendants(matching: .any)["mode.story"].firstMatch.tap()
        app.descendants(matching: .any)["story.open"].firstMatch.tap()
        wander(seed: 53, seconds: 420, "histoire")
    }
}
