#if os(iOS)
import SwiftUI
import UIKit
import CaseEngine
import CaseLibrary

// MARK: - What the game needs before its first screen

/// Everything the desk needs, loaded once at launch.
struct BootData {
    var cases: [CaseFile] = []
    var rules: GameRules?
    var loadError: String?
    var attempts: [Attempt] = []
    var savedGame: SavedInvestigation?
}

/// The real start-up work: fonts, the player's saves, the rules, each case file (decoded off the
/// main thread), the interface sounds, the paper textures. `boot` is published as soon as the game
/// can start (saves, rules, cases); `picturesReady` once the textures are decoded.
@MainActor
@Observable
final class LaunchLoader {
    private(set) var boot: BootData?
    private(set) var picturesReady = false

    private var started = false

    init() {
        // Before the first frame, so the launch screen's label is already set in Plex Mono.
        AppFonts.register()
    }

    func run() async {
        guard !started else { return }
        started = true
        let caseURLs = (try? FileManager.default.contentsOfDirectory(at: CaseLibrary.casesDirectory(english: L10n.english), includingPropertiesForKeys: nil))?
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent } ?? []
        var data = BootData()

        UITestHooks.applyAtLaunch()
        data.attempts = ProgressStore.attempts()
        data.savedGame = SavedInvestigationStore.load()

        do {
            data.rules = try await Task.detached(priority: .userInitiated) { try CaseLibrary.loadRules() }.value
        } catch {
            data.loadError = String(describing: error)
        }

        var cases: [CaseFile] = []
        for url in caseURLs {
            do {
                let file = try await Task.detached(priority: .userInitiated) { () throws -> CaseFile in
                    guard let bytes = try? Data(contentsOf: url) else { throw CaseLoadError.missingFile(url.lastPathComponent) }
                    return try CaseLoader.loadCase(bytes, name: url.lastPathComponent)
                }.value
                cases.append(file)
            } catch {
                data.loadError = data.loadError ?? String(describing: error)
            }
        }
        if caseURLs.isEmpty { data.loadError = data.loadError ?? "Cases" }
        data.cases = data.loadError == nil ? cases.sorted { $0.number < $1.number } : []
        if data.loadError != nil { data.rules = nil }

        AudioDirector.shared.warmUp()
        await Task.yield()

        // The game can start: the launch screen leaves once its minimum time is over.
        boot = data

        await ArtLibrary.warmUp(names: ArtLibrary.launchNames)
        picturesReady = true
    }
}

// MARK: - 01 · Lancement

/// Screen 01 · Lancement: the studio's logo drawn on the desk (the A, the red thread pulled through it,
/// the name on the snap of `akaito_intro_son`), then the game's logo tile. 3.4 s at most when the game
/// is ready; a tap skips to the next screen as soon as the case files are loaded. Drawn in SwiftUI:
/// no video, ever. The system launch screen is the same flat desk (#1A140F), so the hand-over is
/// seamless; the lamp's pool comes up over 600 ms. « Animations réduites »: the finished logo, faded in.
/// Then everything fades out (250 ms) and RootView fades the next screen in (350 ms).
struct LoadingScreen: View {
    let loader: LaunchLoader
    let onFinished: (BootData) -> Void

    private enum Step { case studio, game, leaving }

    @State private var step = Step.studio
    @State private var skipped = false
    /// The lamp comes up over the flat desk of the system launch screen.
    @State private var lampOn = false
    @State private var letter: CGFloat = 0
    @State private var thread: CGFloat = 0
    @State private var title: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false

    private var reduceMotion: Bool { systemReduceMotion || appReduceMotion }

    /// The thread snaps tight, and the name lands, on the sound's hit.
    private static let snap: TimeInterval = 1.42
    private static let studioDuration: Duration = .milliseconds(2500)
    /// Shortest time of the game's tile, so the brand is seen even on a fast iPhone.
    private static let gameDuration: Duration = .milliseconds(900)
    /// Longest wait for the textures (the case files themselves are always waited for).
    private static let maximumDuration: Duration = .seconds(5)
    private static let fadeOut: Duration = .milliseconds(250)
    private static let tileSize: CGFloat = 188
    private static let logoWidth: CGFloat = 210

    var body: some View {
        ZStack {
            Trace.Colors.desk
            TraceDesk()
                .opacity(lampOn ? 1 : 0)
            StudioLogo(width: Self.logoWidth, letter: letter, thread: thread, title: title)
                .opacity(step == .studio ? 1 : 0)
            LogoTile(size: Self.tileSize)
                .shadow(color: Trace.Shadow.print.color, radius: Trace.Shadow.print.radius, y: Trace.Shadow.print.y)
                .opacity(step == .game ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { skipped = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: StudioLogo.name + ", " + L10n.t("launch.loading")))
        .accessibilityIdentifier("launch.loading")
        .task { await loader.run() }
        .task { await drive() }
        .onAppear(perform: draw)
    }

    private func draw() {
        withAnimation(.easeOut(duration: reduceMotion ? 0.2 : 0.6)) { lampOn = true }
        AudioDirector.shared.play("akaito_intro_son", volume: 0.8)
        if reduceMotion {
            (letter, thread) = (1, 1)
            withAnimation(.easeOut(duration: 0.3)) { title = 1 }
        } else {
            withAnimation(.easeInOut(duration: 0.8).delay(0.1)) { letter = 1 }
            withAnimation(.easeIn(duration: Self.snap - 0.6).delay(0.6)) { thread = 1 }
            withAnimation(.easeOut(duration: 0.2).delay(Self.snap)) { title = 1 }
        }
    }

    /// The studio, then the game's tile; waits for the case files (however long) and the textures
    /// (at most until the maximum time), then fades out and hands the boot data over.
    private func drive() async {
        let clock = ContinuousClock()
        let start = clock.now
        while !Task.isCancelled {
            let elapsed = start.duration(to: clock.now)
            if step == .studio, skipped || elapsed >= Self.studioDuration {
                withAnimation(.easeInOut(duration: 0.3)) { step = .game }
            }
            if loader.boot != nil, skipped || elapsed >= Self.studioDuration + Self.gameDuration,
               loader.picturesReady || elapsed >= Self.maximumDuration {
                break
            }
            try? await Task.sleep(for: .milliseconds(40))
        }
        guard !Task.isCancelled, let boot = loader.boot else { return }
        if skipped { AudioDirector.shared.fadeOut("akaito_intro_son") }
        withAnimation(.easeIn(duration: 0.25)) { step = .leaving }
        try? await Task.sleep(for: Self.fadeOut)
        onFinished(boot)
    }
}
#endif
