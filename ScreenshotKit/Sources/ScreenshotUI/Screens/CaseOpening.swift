#if os(iOS)
import SwiftUI
import CaseEngine

/// The opening of a case, played each time a new investigation starts: a black screen, one
/// vibration, ONE notification taken from the phone (`CaseFile.opening`, which the validator keeps
/// free of clues), then the owner's wallpaper lights up and the phone is in the player's hands.
/// Less than 3 seconds; a tap anywhere skips it. The clock starts in `onDone`, never before.
///
/// Only SwiftUI: no video, no picture. Reduced motion: the notification and the wallpaper fade in
/// place. VoiceOver: the notification is a button and waits to be activated, so that the voice is
/// never cut (the clock is not running).
struct CaseOpeningView: View {
    let session: GameSession
    let onDone: () -> Void

    /// The notification is on screen.
    @State private var shown = false
    /// The phone's wallpaper covers the screen.
    @State private var lit = false
    @State private var finished = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false

    private var noMotion: Bool { systemReduceMotion || appReduceMotion }

    /// 0.45 s of black + 2.1 s to read + 0.35 s of light = 2.9 s.
    private enum Timing {
        static let black = Duration.milliseconds(450)
        static let read = Duration.milliseconds(2100)
        static let light = 0.35
    }

    var body: some View {
        ZStack {
            Theme.Colors.openingBlack
                .ignoresSafeArea()
            if let notice = session.caseFile.openingNotification {
                OpeningCard(sender: notice.sender, group: notice.group, text: notice.text)
                    .padding(.horizontal, Theme.Spacing.s4)
                    .opacity(shown ? 1 : 0)
                    .scaleEffect(shown || noMotion ? 1 : 0.94)
                    .offset(y: shown || noMotion ? 0 : 18)
            }
            Wallpaper(style: session.game.device.wallpaper ?? .night)
                .ignoresSafeArea()
                .opacity(lit ? 1 : 0)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { finish() }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text(L10n.t("opening.skip")))
        .accessibilityAction { finish() }
        .accessibilityIdentifier("opening.view")
        .task { await play() }
    }

    private func play() async {
        guard session.caseFile.openingNotification != nil else { return await light() }
        try? await Task.sleep(for: Timing.black)
        guard !Task.isCancelled, !finished else { return }
        Haptics.urgent()
        AudioDirector.shared.play(.vibrate, volume: 0.8)
        AudioDirector.shared.play(.notification, volume: 0.7)
        withAnimation(noMotion ? .easeInOut(duration: 0.2) : Theme.Motion.springNotification) { shown = true }
        guard !UIAccessibility.isVoiceOverRunning else { return }
        try? await Task.sleep(for: Timing.read)
        guard !Task.isCancelled, !finished else { return }
        await light()
    }

    private func light() async {
        withAnimation(.easeOut(duration: Timing.light)) { lit = true }
        try? await Task.sleep(for: .seconds(Timing.light))
        finish()
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        onDone()
    }
}

/// The notification of the opening: the phone's own banner, in the middle of the dark. The text is
/// never cut, at any text size.
private struct OpeningCard: View {
    let sender: String
    let group: String?
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.s4) {
            AppTileGlyph(app: .messages, size: 36)
            VStack(alignment: .leading, spacing: Theme.Spacing.s2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: sender)
                        .font(Theme.Fonts.notificationTitle)
                    Spacer(minLength: Theme.Spacing.s2)
                    Text(L10n.t("notif.now"))
                        .font(Theme.Fonts.dataSmall)
                        .opacity(0.6)
                }
                if let group {
                    Text(verbatim: group)
                        .font(Theme.Fonts.dataSmall)
                        .opacity(0.6)
                }
                Text(verbatim: text)
                    .font(Theme.Fonts.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(Theme.Colors.textPrimary)
        .padding(Theme.Spacing.s5)
        .background(RoundedRectangle(cornerRadius: Theme.Radius.banner, style: .continuous).fill(Theme.Colors.bgBubbleIn))
        .environment(\.colorScheme, .light)
    }
}
#endif
