#if os(iOS)
import Foundation
import CaseEngine

/// Game settings, stored on the device.
enum Preferences {
    static let vibrationsKey = "screenshot.vibrations"
    static let reduceMotionKey = "screenshot.reduceMotion"
    static let soundsKey = "screenshot.sounds"
    /// The Bureau's selected mode segment (Enquêtes · Alibi · Histoire), remembered (UX V3 §6-01).
    static let deskModeKey = "conclude.desk.mode"
    /// « Temps détendu » (final handoff §M): the timer is 1.5 × longer, without penalty.
    static let relaxedTimeKey = "conclude.relaxedTime"

    /// The way of investigating last chosen (« Tranquille », or a level with a countdown).
    static let paceKey = "conclude.pace"

    /// The cases whose briefing already played by itself (once per case; replayed on demand).
    static let briefingsKey = "conclude.briefingsPlayed"

    /// Reminders wanted (Paramètres); iOS has its own say.
    static let remindersKey = "conclude.reminders"

    /// The App Store review request was made (once per install).
    static let reviewAskedKey = "conclude.reviewAsked"
    /// The thank-you screen (every investigation solved) was shown.
    static let thanksShownKey = "conclude.thanksShown"

    /// The version whose news was shown, or the one first installed (« Quoi de neuf »).
    static let newsSeenKey = "conclude.newsSeen"
    /// The App Store's version: when it was last asked, its number, the iOS it needs.
    static let storeAskedKey = "conclude.store.asked"
    static let storeVersionKey = "conclude.store.version"
    static let storeSystemKey = "conclude.store.system"

    static var sounds: Bool {
        UserDefaults.standard.object(forKey: soundsKey) as? Bool ?? true
    }

    static var vibrations: Bool {
        UserDefaults.standard.object(forKey: vibrationsKey) as? Bool ?? true
    }

    /// nil until the player has answered « Comment voulez-vous enquêter ? ».
    static var pace: Challenge? {
        get { UserDefaults.standard.string(forKey: paceKey).flatMap(Challenge.init(rawValue:)) }
        set { UserDefaults.standard.set(newValue?.rawValue, forKey: paceKey) }
    }

    /// The remembered level, when this case offers it.
    static func level(among levels: Set<Challenge>) -> Challenge {
        guard let pace, levels.contains(pace) else { return .detective }
        return pace
    }

    static var relaxedTime: Bool {
        UserDefaults.standard.bool(forKey: relaxedTimeKey)
    }

    /// Timer factor applied when a case starts in « Temps détendu ».
    static let relaxedTimeFactor = 1.5
}
#endif
