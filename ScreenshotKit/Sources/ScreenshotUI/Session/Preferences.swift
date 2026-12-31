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

    /// The App Store review request was made: once and for all before the 2.0, now with its date.
    static let reviewAskedKey = "conclude.reviewAsked"
    static let reviewDateKey = "conclude.reviewDate"
    /// The page that explains the reminders: how many times, and when.
    static let offerCountKey = "conclude.offer.count"
    static let offerDateKey = "conclude.offer.date"
    /// The reminders the player does not want, by category.
    static let mutedRemindersKey = "conclude.reminders.muted"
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

    /// When Apple's review request was last made; someone asked before the 2.0 counts as asked at the update.
    static var reviewDate: Date? {
        get {
            let defaults = UserDefaults.standard
            if let date = defaults.object(forKey: reviewDateKey) as? Date { return date }
            guard defaults.bool(forKey: reviewAskedKey) else { return nil }
            defaults.set(Date(), forKey: reviewDateKey)
            return .now
        }
        set { UserDefaults.standard.set(newValue, forKey: reviewDateKey) }
    }

    static var mutedReminders: Set<ReminderCategory> {
        get { Set((UserDefaults.standard.stringArray(forKey: mutedRemindersKey) ?? []).compactMap(ReminderCategory.init(rawValue:))) }
        set { UserDefaults.standard.set(newValue.map(\.rawValue).sorted(), forKey: mutedRemindersKey) }
    }

    static var relaxedTime: Bool {
        UserDefaults.standard.bool(forKey: relaxedTimeKey)
    }

    /// Timer factor applied when a case starts in « Temps détendu ».
    static let relaxedTimeFactor = 1.5
}
#endif
