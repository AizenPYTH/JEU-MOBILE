import Foundation

/// A reminder the phone itself will show if the player does not come back (no server).
public struct Reminder: Equatable, Sendable {
    public enum Subject: Equatable, Sendable {
        /// An investigation was left open.
        case paused(caseID: String)
        /// A case nobody has solved yet waits on the desk.
        case waiting(caseID: String)
        /// « L'affaire du jour » of that day.
        case daily
    }

    public var subject: Subject
    /// Days after the player left (1 = tomorrow).
    public var day: Int
    public var date: Date

    /// The same subject again: other words.
    public var isSecond: Bool

    public init(subject: Subject, day: Int, date: Date, isSecond: Bool) {
        self.subject = subject
        self.day = day
        self.date = date
        self.isSecond = isSecond
    }
}

/// When a player who left is called back: early evening, one a day at most, then silence. Rewritten
/// every time the game is left, erased every time it is opened.
public enum ReminderPlan {
    public static let hour = 18
    public static let minute = 30
    /// Days after leaving: an open investigation is colder sooner than a closed folder.
    static let pausedDays = [1, 4]
    static let waitingDays = [2, 7]
    /// The other days of the first week, for « L'affaire du jour »; then silence.
    static let lastDailyDay = 7

    /// - Parameters:
    ///   - left: when the player left the game.
    ///   - paused: the investigation in progress, if any.
    ///   - waiting: the next case to solve, if any.
    ///   - daily: « L'affaire du jour » is playable.
    public static func plan(left: Date, calendar: Calendar, paused: String?, waiting: String?,
                            daily: Bool = false) -> [Reminder] {
        var subjects: [Int: (subject: Reminder.Subject, isSecond: Bool)] = [:]
        if daily {
            for day in 1...lastDailyDay { subjects[day] = (.daily, false) }
        }
        if let paused {
            for (index, day) in pausedDays.enumerated() { subjects[day] = (.paused(caseID: paused), index > 0) }
        } else if let waiting {
            for (index, day) in waitingDays.enumerated() { subjects[day] = (.waiting(caseID: waiting), index > 0) }
        }
        return subjects.sorted { $0.key < $1.key }.compactMap { day, entry in
            guard let morning = calendar.date(byAdding: .day, value: day, to: calendar.startOfDay(for: left)),
                  let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: morning) else { return nil }
            return Reminder(subject: entry.subject, day: day, date: date, isSecond: entry.isSecond)
        }
    }
}
