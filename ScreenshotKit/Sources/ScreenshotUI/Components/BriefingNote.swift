#if os(iOS)
import SwiftUI
import CaseEngine

/// « VOCAL DU COMMANDANT LACAZE » on the case file: play button, wave, length, and the words. It
/// plays by itself the first time a case is opened (never over VoiceOver, never with the sounds
/// off, silent with the iPhone's switch), stops at a touch and when the screen goes. Free: the
/// clock is not running yet.
struct BriefingNote: View {
    let caseID: String
    let briefing: CaseBriefing
    /// The case is in progress or already played: no playing by itself.
    var quiet = false

    @State private var reading = false
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    private var id: String { "briefing-" + caseID }

    var body: some View {
        let playable = VoicePlayer.shared.canPlay(briefing.audio)
        let playing = VoicePlayer.shared.playing == id
        VStack(alignment: .leading, spacing: Trace.Spacing.s) {
            Text(L10n.t("briefing.voice"))
                .fieldLabel(Trace.Colors.ink2)
                .accessibilityAddTraits(.isHeader)
            if playable {
                Button {
                    VoicePlayer.shared.toggle(id, audio: briefing.audio)
                    Haptics.selection()
                } label: {
                    HStack(spacing: Trace.Spacing.m) {
                        Image(systemName: playing ? "stop.circle.fill" : "play.circle.fill")
                            .font(.title)
                        VoiceWave(seed: id)
                            .frame(maxWidth: .infinity)
                            .frame(height: 24)
                            .accessibilityHidden(true)
                        Text(verbatim: String(format: "%d:%02d", briefing.seconds / 60, briefing.seconds % 60))
                            .font(Trace.Fonts.data)
                    }
                    .foregroundStyle(playing ? Trace.Colors.red : Trace.Colors.ink)
                    .padding(.horizontal, Trace.Spacing.m)
                    .frame(minHeight: Trace.Height.row)
                    .overlay(Rectangle().strokeBorder(Trace.Colors.ink.opacity(0.35), lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel(Text(L10n.t("briefing.voice")))
                .accessibilityHint(Text(L10n.t(playing ? "voice.stop" : "briefing.play")))
                .accessibilityIdentifier("briefing.voice")
            }
            if reading || !playable {
                Text(briefing.text)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("briefing.text")
            }
            if playable {
                Button(L10n.t(reading ? "briefing.hideText" : "briefing.readText")) {
                    reading.toggle()
                    Haptics.selection()
                }
                .buttonStyle(TextLinkStyle(onPaper: true))
                .accessibilityIdentifier("briefing.read")
            }
        }
        .task { await playOnce() }
        .onDisappear { if VoicePlayer.shared.playing == id { VoicePlayer.shared.stop() } }
    }

    private func playOnce() async {
        let defaults = UserDefaults.standard
        var heard = defaults.stringArray(forKey: Preferences.briefingsKey) ?? []
        guard !quiet, !voiceOver, !heard.contains(caseID), VoicePlayer.shared.canPlay(briefing.audio) else { return }
        // The folder opens first.
        try? await Task.sleep(for: .milliseconds(900))
        guard !Task.isCancelled, VoicePlayer.shared.playing == nil else { return }
        heard.append(caseID)
        defaults.set(heard, forKey: Preferences.briefingsKey)
        VoicePlayer.shared.toggle(id, audio: briefing.audio)
    }
}
#endif
