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
        /// Days in a row that end tonight.
        case streak(days: Int)
        /// Cases brought by the last update, not opened yet.
        case news(count: Int)
        /// A distinction within reach.
        case distinction(Distinction)
        /// A rank within reach: investigations left.
        case rank(left: Int)
        /// A missing person waits.
        case search(levelID: String)
        /// The week ends: objectives left.
        case week(left: Int)
        /// Two weeks, then a month away.
        case away

        /// What the player can turn off, one by one.
        public var category: ReminderCategory {
            switch self {
            case .paused, .waiting, .search: .cases
            case .daily, .streak: .daily
            case .news, .distinction, .rank, .week: .progress
            case .away: .comeback
            }
        }
    }

    public var subject: Subject
    /// Days after the player left (0 = tonight, only to protect a streak).
    public var day: Int
    public var date: Date

    /// Which wording: the same subject never says the same thing twice in a row.
    public var variant: Int

    public init(subject: Subject, day: Int, date: Date, variant: Int = 0) {
        self.subject = subject
        self.day = day
        self.date = date
        self.variant = variant
    }
}

public enum ReminderCategory: String, CaseIterable, Sendable {
    case daily, cases, progress, comeback
}

/// When a player who left is called back: one a day at most, at the hour they usually play, quieter and
/// quieter, then silence. Rewritten every time the game is left, erased every time it is opened.
public enum ReminderPlan {
    /// Without habits yet.
    public static let hour = 18
    public static let minute = 30
    static let earliest = 11, latest = 20
    /// The streak's last call, the same evening.
    static let streakHour = 20

    /// What the game knows when it is left.
    public struct Situation: Sendable {
        /// The investigation in progress, if any.
        public var paused: String?
        /// The next case to solve, if any.
        public var waiting: String?
        /// Cases of the last update never opened.
        public var newCases = 0
        /// « L'affaire du jour » exists; it was finished today.
        public var daily = false
        public var dailyDone = false
        public var streak = 0
        public var distinction: Distinction?
        /// Investigations left before the next rank.
        public var rankLeft: Int?
        public var search: String?
        /// Objectives of the week not met yet.
        public var weekLeft = 0
        /// Hours at which the game was last opened (local, 0–23).
        public var hours: [Int] = []
        public var allowed = Set(ReminderCategory.allCases)

        public init() {}
    }

    /// The hour the player usually opens the game, inside a decent part of the day.
    public static func usualHour(_ hours: [Int]) -> Int {
        guard hours.count >= 3 else { return hour }
        return min(latest, max(earliest, hours.sorted()[hours.count / 2]))
    }

    public static func plan(left: Date, calendar: Calendar, situation s: Situation) -> [Reminder] {
        let usual = usualHour(s.hours)
        let today = DayStamp(left, calendar: calendar)
        var result: [Reminder] = []

        func add(_ subject: Reminder.Subject, day: Int, hour: Int, variant: Int) {
            guard s.allowed.contains(subject.category),
                  let morning = calendar.date(byAdding: .day, value: day, to: calendar.startOfDay(for: left)),
                  let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: morning), date > left else { return }
            result.append(Reminder(subject: subject, day: day, date: date, variant: variant))
        }

        // Tonight, only for a streak that would be lost, and only with two hours of peace since the visit.
        if s.daily, !s.dailyDone, s.streak >= 2,
           let evening = calendar.date(bySettingHour: streakHour, minute: minute, second: 0, of: left),
           evening.timeIntervalSince(left) >= 2 * 3600 {
            add(.streak(days: s.streak), day: 0, hour: streakHour, variant: today.index)
        }

        // The first week: the most useful thing of each day, never the same two days in a row if possible.
        var queues: [Int: [Reminder.Subject]] = [:]
        func offer(_ subject: Reminder.Subject?, on days: Int...) {
            guard let subject, s.allowed.contains(subject.category) else { return }
            for day in days { queues[day, default: []].append(subject) }
        }
        if s.daily, s.dailyDone, s.streak >= 3 { offer(.streak(days: s.streak), on: 1) }
        offer(s.paused.map { .paused(caseID: $0) }, on: 1, 4)
        if s.newCases > 0 { offer(.news(count: s.newCases), on: 2) }
        if s.paused == nil { offer(s.waiting.map { .waiting(caseID: $0) }, on: 2, 7) }
        if let left = s.rankLeft, left <= 2 { offer(.rank(left: left), on: 3) }
        offer(s.distinction.map { .distinction($0) }, on: 3, 6)
        offer(s.search.map { .search(levelID: $0) }, on: 5)
        // Sunday: what the week still asks.
        if s.weekLeft > 0, today.weekday < 6 { offer(.week(left: s.weekLeft), on: 6 - today.weekday) }
        for day in 1...7 {
            if let subject = queues[day]?.first {
                add(subject, day: day, hour: usual, variant: today.index + day)
            } else if s.daily {
                add(.daily, day: day, hour: usual, variant: today.index + day)
            }
        }
        // Then twice more, and silence.
        add(.away, day: 14, hour: usual, variant: 0)
        add(.away, day: 30, hour: usual, variant: 1)
        return result
    }
}

/// The page that explains the reminders, before iOS' own question or after a refusal: rarely, and never
/// again after three times. iOS' decision is never worked around: after a refusal, only its settings page
/// can change it, and only the player opens it.
public enum ReminderOffer {
    public enum Page: Equatable, Sendable {
        /// iOS was never asked: « Activer les rappels » brings its question.
        case ask
        /// Refused: « Ouvrir les réglages ».
        case settings
    }

    public static let maxTimes = 3
    public static let daysBetween = 14

    /// - Parameters:
    ///   - undecided: iOS was never asked.
    ///   - refused: iOS was told no.
    ///   - wanted: the switch of the game's settings.
    ///   - finished: investigations, checks, challenges and searches finished so far.
    ///   - shown: how many times the page was shown; `last`, when.
    public static func page(undecided: Bool, refused: Bool, wanted: Bool, finished: Int, shown: Int, last: Date?,
                            now: Date) -> Page? {
        guard wanted, undecided || refused, finished >= 1, shown < maxTimes else { return nil }
        if let last, now.timeIntervalSince(last) < Double(daysBetween) * 86_400 { return nil }
        // A refusal is respected longer: something more must have been played since.
        if refused, finished < 3 * (shown + 1) { return nil }
        return undecided ? .ask : .settings
    }
}
