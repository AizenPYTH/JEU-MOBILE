#if os(iOS)
import AVFoundation
import Foundation

/// The game's few sounds, each with a narrative job: the seized phone (vibration, notifications,
/// unlock, keypad) and the case file (stamp, paper, folder). The story's rooms are named by its
/// scenes. Sounds follow the "Sons" setting and the silent switch (ambient session), and never
/// interrupt the player's own music.
@MainActor
final class AudioDirector {
    static let shared = AudioDirector()

    enum Sound: String, CaseIterable {
        case vibrate, notification, unlock, key, tick
        /// The case file: a dry stamp, a sheet of paper, a folder.
        case stamp, paper, folder
    }

    private var players: [String: AVAudioPlayer] = [:]
    private var sessionReady = false

    private init() {}

    private var enabled: Bool { Preferences.sounds }

    private func prepareSession() {
        guard !sessionReady else { return }
        sessionReady = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    private func player(for name: String) -> AVAudioPlayer? {
        if let existing = players[name] { return existing }
        guard let url = Bundle.module.url(forResource: name, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player.prepareToPlay()
        players[name] = player
        return player
    }

    /// Launch: loads and primes the interface sounds (paper, stamps, notifications…) so the first
    /// one plays without a delay.
    func warmUp() {
        // The session is set to « ambient, mix with others » before any player is primed: a primed
        // player on the default session would stop the music the player is listening to.
        prepareSession()
        for sound in Sound.allCases {
            _ = player(for: sound.rawValue)
        }
    }

    /// A one-off sound (unknown names are ignored: a case may name sounds a later version adds).
    func play(_ name: String, volume: Float = 1) {
        guard enabled else { return }
        // Before the player exists: see `warmUp`.
        prepareSession()
        guard let player = player(for: name) else { return }
        player.numberOfLoops = 0
        player.volume = volume
        player.currentTime = 0
        player.play()
    }

    func play(_ sound: Sound, volume: Float = 1) { play(sound.rawValue, volume: volume) }

    /// Fades a one-off sound out (the studio's jingle, when the player skips it).
    func fadeOut(_ name: String, duration: TimeInterval = 0.3) {
        players[name]?.setVolume(0, fadeDuration: duration)
    }

    /// A looping ambience, faded in.
    func loop(_ name: String, volume: Float = 0.6, fadeIn: TimeInterval = 1.2) {
        guard enabled, let player = player(for: name) else { return }
        prepareSession()
        player.numberOfLoops = -1
        if !player.isPlaying {
            player.volume = 0
            player.currentTime = 0
            player.play()
        }
        player.setVolume(volume, fadeDuration: fadeIn)
    }

    /// Fades out and stops every looping ambience (the ones not in `keeping`).
    func stopAmbience(keeping: Set<String> = [], fadeOut: TimeInterval = 0.8) {
        for (name, player) in players where player.numberOfLoops == -1 && !keeping.contains(name) && player.isPlaying {
            player.setVolume(0, fadeDuration: fadeOut)
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(fadeOut))
                if player.volume == 0 { player.stop() }
            }
        }
    }
}
#endif
