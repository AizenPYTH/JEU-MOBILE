#if os(iOS)
import AVFoundation
import Foundation
import Observation

/// Plays the recordings of voice messages (Resources/Voices), one at a time. A message without a
/// recording, or with the sounds off, is only read: `canPlay` is false.
@MainActor
@Observable
final class VoicePlayer {
    static let shared = VoicePlayer()

    /// The message being played.
    private(set) var playing: String?
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var ending: Task<Void, Never>?

    /// The recording in the game's language: `v_c01.m4a` in French, `v_c01_en.m4a` in English.
    private static func url(_ audio: String?) -> URL? {
        audio.flatMap { Bundle.module.url(forResource: L10n.english ? $0 + "_en" : $0, withExtension: "m4a") }
    }

    func canPlay(_ audio: String?) -> Bool { Preferences.sounds && Self.url(audio) != nil }

    /// Seconds left in the recording being played.
    var remaining: Double { player.map { $0.isPlaying ? max(0, $0.duration - $0.currentTime) : 0 } ?? 0 }

    /// Plays the recording from its beginning, or stops it if it is the one playing.
    func toggle(_ messageID: String, audio: String?) {
        if playing == messageID { stop(); return }
        stop()
        guard canPlay(audio), let url = Self.url(audio), let player = try? AVAudioPlayer(contentsOf: url) else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        guard player.play() else { return }
        self.player = player
        playing = messageID
        ending = Task { [weak self] in
            try? await Task.sleep(for: .seconds(player.duration + 0.1))
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }

    func stop() {
        ending?.cancel()
        ending = nil
        player?.stop()
        player = nil
        playing = nil
    }
}
#endif
