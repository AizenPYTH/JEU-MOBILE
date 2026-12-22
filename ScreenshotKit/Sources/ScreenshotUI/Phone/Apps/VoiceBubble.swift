#if os(iOS)
import SwiftUI
import CaseEngine

/// What a message says in one line, as far as the player knows: its words, « Message vocal · 0:13 »
/// for a voice message not heard yet, « Photo » for a photo alone.
enum MessageText {
    static func shown(_ message: Message, in game: Investigation) -> String {
        if let text = game.knownText(of: message) { return text }
        if let voice = message.voice { return L10n.f("voice.label", duration(voice)) }
        return L10n.t("item.photo")
    }

    /// « 0:13 ».
    static func duration(_ voice: VoiceNote) -> String {
        String(format: "%d:%02d", voice.seconds / 60, voice.seconds % 60)
    }
}

/// The inside of a voice message's bubble: play button, wave, length; then its transcript. The first
/// tap costs the time of `rules.json`; after that the transcript stays and the recording replays free.
struct VoiceBubble: View {
    let message: Message
    let voice: VoiceNote
    let session: GameSession
    let color: Color

    var body: some View {
        let heard = session.game.isHeard(message)
        let playable = VoicePlayer.shared.canPlay(voice.audio)
        let playing = VoicePlayer.shared.playing == message.id
        VStack(alignment: .leading, spacing: Theme.Spacing.s3) {
            if heard && !playable {
                strip(symbol: "waveform")
            } else {
                Button {
                    if !heard { session.perform { $0.listen(to: message.id) } }
                    VoicePlayer.shared.toggle(message.id, audio: voice.audio)
                } label: {
                    strip(symbol: playing ? "stop.circle.fill" : playable ? "play.circle.fill" : "text.bubble")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(L10n.f("voice.label", MessageText.duration(voice))))
                .accessibilityHint(Text(action(heard: heard, playable: playable, playing: playing)))
                .accessibilityIdentifier("voice.\(message.id)")
            }
            if heard {
                if let text = message.text {
                    Text(text).font(Theme.Fonts.body)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("voice.transcript.\(message.id)")
                }
            } else {
                Text(action(heard: false, playable: playable, playing: false))
                    .font(Theme.Fonts.caption)
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(color)
        .onDisappear { if VoicePlayer.shared.playing == message.id { VoicePlayer.shared.stop() } }
    }

    private func action(heard: Bool, playable: Bool, playing: Bool) -> String {
        if playing { return L10n.t("voice.stop") }
        if heard { return L10n.t("voice.replay") }
        return L10n.f(playable ? "voice.listen" : "voice.read", session.rules.timeCosts.listenVoice)
    }

    private func strip(symbol: String) -> some View {
        HStack(spacing: Theme.Spacing.s3) {
            Image(systemName: symbol).font(.title2)
            VoiceWave(seed: message.id)
                .frame(width: 96, height: 22)
                .accessibilityHidden(true)
            Text(MessageText.duration(voice)).font(Theme.Fonts.data).monospacedDigit()
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// The bars of a voice message: always the same for the same message.
private struct VoiceWave: Shape {
    let seed: String

    func path(in rect: CGRect) -> Path {
        var state = seed.utf8.reduce(UInt32(7)) { ($0 &* 31) &+ UInt32($1) }
        var path = Path()
        let step: CGFloat = 5
        var x = rect.minX
        while x + 2.5 <= rect.maxX {
            state = state &* 1_103_515_245 &+ 12_345
            let height = rect.height * (0.2 + 0.8 * CGFloat((state >> 16) % 100) / 100)
            path.addRoundedRect(in: CGRect(x: x, y: rect.midY - height / 2, width: 2.5, height: height),
                                cornerSize: CGSize(width: 1.2, height: 1.2))
            x += step
        }
        return path
    }
}
#endif
