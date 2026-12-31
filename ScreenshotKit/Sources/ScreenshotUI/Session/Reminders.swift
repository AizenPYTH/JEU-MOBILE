#if os(iOS)
import CaseEngine
import Foundation
import Observation
import UIKit
@preconcurrency import UserNotifications

/// The reminders on this phone: the game explains them (`RemindersPage`), then iOS asks its question, once;
/// they are written when the game is left and erased when it is opened. Local only: no server, no token, nothing sent.
enum Reminders {
    private static let prefix = "conclude.reminder."
    fileprivate static let caseKey = "case"
    /// What the reminder of « L'affaire du jour » carries instead of a case.
    static let dailyID = "daily"
    static let searchID = "search"
    static let profileID = "profile"

    /// The player's own switch (Paramètres), on by default.
    private static var wanted: Bool {
        get { UserDefaults.standard.object(forKey: Preferences.remindersKey) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: Preferences.remindersKey) }
    }

    private static func status() async -> UNAuthorizationStatus {
        await withCheckedContinuation { (done: CheckedContinuation<UNAuthorizationStatus, Never>) in
            UNUserNotificationCenter.current().getNotificationSettings { @Sendable settings in
                done.resume(returning: settings.authorizationStatus)
            }
        }
    }

    /// iOS' own question; never shown twice by the system.
    private static func request() async -> Bool {
        await withCheckedContinuation { (done: CheckedContinuation<Bool, Never>) in
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { @Sendable granted, _ in
                done.resume(returning: granted)
            }
        }
    }

    /// The page to show now, if any: rarely, after something was finished, never after three times.
    static func offer(finished: Int, now: Date = .now) async -> ReminderOffer.Page? {
        let status = await status()
        let defaults = UserDefaults.standard
        return ReminderOffer.page(undecided: status == .notDetermined, refused: status == .denied, wanted: wanted, finished: finished,
                                  shown: defaults.integer(forKey: Preferences.offerCountKey),
                                  last: defaults.object(forKey: Preferences.offerDateKey) as? Date, now: now)
    }

    static func noteOffer(_ now: Date = .now) {
        let defaults = UserDefaults.standard
        defaults.set(defaults.integer(forKey: Preferences.offerCountKey) + 1, forKey: Preferences.offerCountKey)
        defaults.set(now, forKey: Preferences.offerDateKey)
    }

    /// The page's button: iOS' own question, or its settings page after a refusal.
    static func accept(_ page: ReminderOffer.Page) async {
        switch page {
        case .ask: _ = await request()
        case .settings: await openSystemSettings()
        }
    }

    static func isRefused() async -> Bool { await status() == .denied }

    /// Reminders really arrive: wanted here and allowed by iOS.
    static func areOn() async -> Bool {
        guard wanted else { return false }
        let status = await status()
        return status == .authorized || status == .provisional
    }

    /// The switch of the settings; returns its new position. Refused in iOS: only iOS can change that,
    /// its page opens.
    static func set(_ on: Bool) async -> Bool {
        wanted = on
        guard on else {
            clear()
            return false
        }
        switch await status() {
        case .notDetermined:
            return await request()
        case .denied:
            await openSystemSettings()
            return false
        default:
            return true
        }
    }

    @MainActor
    private static func openSystemSettings() {
        guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    static func clear() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    /// The game was left: what to say, and when. `texts` gives the title and the line of a reminder.
    static func write(_ plan: [Reminder], texts: (Reminder) -> (title: String, body: String)?) {
        clear()
        guard wanted else { return }
        for reminder in plan {
            guard let text = texts(reminder) else { continue }
            let content = UNMutableNotificationContent()
            content.title = text.title
            content.body = text.body
            content.sound = .default
            content.userInfo = [caseKey: reminder.target]
            let when = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
            var trigger: UNNotificationTrigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
            #if DEBUG
            // UI tests: « -UITestReminderDelay <seconds> » does not wait for tomorrow evening.
            let delay = UserDefaults.standard.integer(forKey: "UITestReminderDelay")
            if delay > 0 { trigger = UNTimeIntervalNotificationTrigger(timeInterval: Double(delay * max(1, reminder.day)), repeats: false) }
            #endif
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: prefix + "\(reminder.day)", content: content, trigger: trigger))
        }
    }
}

private extension Reminder {
    /// What a touch opens: a case, « L'affaire du jour », the searches, the investigator's file, or the Bureau.
    var target: String {
        switch subject {
        case .paused(let id), .waiting(let id): id
        case .daily, .streak: Reminders.dailyID
        case .search: Reminders.searchID
        case .distinction, .rank, .week: Reminders.profileID
        case .news, .away: ""
        }
    }
}

/// A reminder was touched: the case it speaks of, until the game opens it.
@MainActor @Observable
final class ReminderInbox {
    static let shared = ReminderInbox()
    var caseID: String?
}

/// Set before the end of the launch, or iOS drops the touch that started the game.
public final class ReminderDelegate: NSObject, UNUserNotificationCenterDelegate, Sendable {
    private static let shared = ReminderDelegate()

    public static func install() {
        UNUserNotificationCenter.current().delegate = shared
    }

    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                       withCompletionHandler completionHandler: @escaping () -> Void) {
        let caseID = response.notification.request.content.userInfo[Reminders.caseKey] as? String
        Task { @MainActor in ReminderInbox.shared.caseID = caseID }
        completionHandler()
    }
}
#endif
