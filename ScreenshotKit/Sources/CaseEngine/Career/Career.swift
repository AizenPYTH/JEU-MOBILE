import Foundation

/// Something finished in the game, whatever the mode: what the statistics, the distinctions, the week's
/// objectives and the recent activity are counted from. Nothing new is saved for the investigations and
/// the checks: their attempts have been kept since the first version.
public struct CareerEvent: Equatable, Sendable {
    public enum Mode: String, Codable, Sendable, CaseIterable {
        case investigation, alibi, daily, search
    }

    public var mode: Mode
    /// The case, the challenge or the search.
    public var id: String
    public var date: Date
    public var success: Bool
    /// The mark (%) of a ranked investigation or check; the stars of a search.
    public var mark: Int?
    /// Solved without any help (investigation), or at the first try (challenge, search).
    public var clean: Bool
    /// Every useful piece was found.
    public var thorough: Bool
    /// The culprit gave everything up during the confrontation.
    public var confessed: Bool

    public init(mode: Mode, id: String, date: Date, success: Bool, mark: Int? = nil, clean: Bool = false,
                thorough: Bool = false, confessed: Bool = false) {
        self.mode = mode
        self.id = id
        self.date = date
        self.success = success
        self.mark = mark
        self.clean = clean
        self.thorough = thorough
        self.confessed = confessed
    }
}

/// Every event, and what else the career needs to know.
public struct Career: Sendable {
    public var events: [CareerEvent]
    /// Days with a finished « affaire du jour ».
    public var playedDays: Set<DayStamp>
    public var today: DayStamp
    /// How many investigations, checks and searches the game holds.
    public var totals: [CareerEvent.Mode: Int]
    /// Best stars of each search.
    public var searchStars: [String: Int]
    /// Weeks whose three objectives were met.
    public var weeksDone: Set<Int>

    public init(events: [CareerEvent], playedDays: Set<DayStamp> = [], today: DayStamp,
                totals: [CareerEvent.Mode: Int] = [:], searchStars: [String: Int] = [:], weeksDone: Set<Int> = []) {
        self.events = events
        self.playedDays = playedDays
        self.today = today
        self.totals = totals
        self.searchStars = searchStars
        self.weeksDone = weeksDone
    }

    /// Different cases of a mode with a success.
    public func solved(_ mode: CareerEvent.Mode) -> Int {
        Set(events.filter { $0.mode == mode && $0.success }.map(\.id)).count
    }

    public func finished(_ mode: CareerEvent.Mode) -> Int { events.filter { $0.mode == mode }.count }

    /// Successes out of finished attempts, in %, nil before the first.
    public func successRate(_ mode: CareerEvent.Mode) -> Int? {
        let all = events.filter { $0.mode == mode }
        guard !all.isEmpty else { return nil }
        return all.filter(\.success).count * 100 / all.count
    }

    /// Average mark of the ranked investigations.
    public var averageMark: Int? {
        let marks = events.filter { $0.mode == .investigation }.compactMap(\.mark)
        return marks.isEmpty ? nil : marks.reduce(0, +) / marks.count
    }

    public var bestMark: Int? { events.filter { $0.mode == .investigation }.compactMap(\.mark).max() }

    public var rank: Rank { Rank.forSolved(solved(.investigation)) }
    public var streak: Int { DailyStreak.count(playedDays, today: today) }
    public var bestStreak: Int { DailyStreak.best(playedDays) }
    public var stars: Int { searchStars.values.reduce(0, +) }

    /// The last things finished, the most recent first.
    public func recent(_ count: Int) -> [CareerEvent] {
        Array(events.sorted { $0.date > $1.date }.prefix(count))
    }
}

extension DailyStreak {
    /// The longest run of days in a row.
    public static func best(_ played: Set<DayStamp>) -> Int {
        var best = 0
        for day in played where !played.contains(day.previous) {
            var length = 1
            while played.contains(DayStamp(index: day.index + length)) { length += 1 }
            best = max(best, length)
        }
        return best
    }
}

extension DayStamp {
    /// Weeks from Monday to Sunday, counted like the days.
    public var week: Int { (index - weekday) / 7 }
}

// MARK: - Distinctions

/// What the investigator's file can carry. Once earned, a distinction is kept with its date (the app saves
/// it): a later version may bring new cases without taking anything back.
public enum Distinction: String, CaseIterable, Sendable {
    // The four of the first versions, at the same conditions.
    case firstCase, noHelp, perfect, thorough
    case fiveCases, tenCases, everyCase
    case confession, fiveConfessions
    case firstAlibi, everyAlibi
    case firstSearch, tenSearches, everySearch, fifteenPerfectSearches
    case streak3, streak7, streak30
    case tenDailies, fiftyDailies, fiveFirstTries
    case firstWeek, fourWeeks
    case everyMode

    /// How far the player is, and what it takes.
    public func progress(in career: Career) -> (value: Int, goal: Int) {
        let cases = career.events.filter { $0.mode == .investigation }
        func total(_ mode: CareerEvent.Mode) -> Int { max(1, career.totals[mode] ?? 1) }
        func seen(_ test: (CareerEvent) -> Bool) -> Int { cases.contains(where: test) ? 1 : 0 }
        switch self {
        case .firstCase: return (min(1, career.solved(.investigation)), 1)
        case .noHelp: return (seen { $0.success && $0.clean }, 1)
        case .perfect: return (seen { ($0.mark ?? 0) >= 100 }, 1)
        case .thorough: return (seen(\.thorough), 1)
        case .fiveCases: return (career.solved(.investigation), 5)
        case .tenCases: return (career.solved(.investigation), 10)
        case .everyCase: return (career.solved(.investigation), total(.investigation))
        case .confession: return (seen(\.confessed), 1)
        case .fiveConfessions: return (Set(cases.filter(\.confessed).map(\.id)).count, 5)
        case .firstAlibi: return (min(1, career.solved(.alibi)), 1)
        case .everyAlibi: return (career.solved(.alibi), total(.alibi))
        case .firstSearch: return (min(1, career.solved(.search)), 1)
        case .tenSearches: return (career.solved(.search), 10)
        case .everySearch: return (career.solved(.search), total(.search))
        case .fifteenPerfectSearches: return (career.searchStars.values.filter { $0 >= SearchPlay.maxStars }.count, 15)
        case .streak3: return (career.bestStreak, 3)
        case .streak7: return (career.bestStreak, 7)
        case .streak30: return (career.bestStreak, 30)
        case .tenDailies: return (career.playedDays.count, 10)
        case .fiftyDailies: return (career.playedDays.count, 50)
        case .fiveFirstTries: return (career.events.filter { $0.mode == .daily && $0.success && $0.clean }.count, 5)
        case .firstWeek: return (career.weeksDone.count, 1)
        case .fourWeeks: return (career.weeksDone.count, 4)
        case .everyMode: return (CareerEvent.Mode.allCases.filter { career.solved($0) > 0 }.count, CareerEvent.Mode.allCases.count)
        }
    }

    public func isEarned(in career: Career) -> Bool {
        let p = progress(in: career)
        return p.value >= p.goal
    }

    public static func earned(in career: Career) -> [Distinction] { allCases.filter { $0.isEarned(in: career) } }

    /// The one closest to being earned: worth telling the player about.
    public static func closest(in career: Career) -> Distinction? {
        func share(_ d: Distinction) -> Double {
            let p = d.progress(in: career)
            return Double(p.value) / Double(p.goal)
        }
        let open = allCases.filter { !$0.isEarned(in: career) && $0.progress(in: career).value > 0 }
        return open.max { share($0) < share($1) }
    }
}

// MARK: - The week

/// Three objectives a week, the same for everyone, new on Monday. They count what is finished during the
/// week, already solved cases included: there is always something left to play.
public struct WeeklyObjective: Equatable, Sendable {
    public enum Kind: String, CaseIterable, Sendable {
        case solveCases, solveWithoutHelp, highMark, checkAlibi, dailyDays, dailyFirstTry, findPeople, threeStars, threeModes
    }

    public var kind: Kind
    public var goal: Int

    public init(kind: Kind, goal: Int) {
        self.kind = kind
        self.goal = goal
    }

    /// One around the investigations, one around « L'affaire du jour », one around the other modes.
    static let investigations = [WeeklyObjective(kind: .solveCases, goal: 1), .init(kind: .highMark, goal: 1),
                                 .init(kind: .solveCases, goal: 2), .init(kind: .solveWithoutHelp, goal: 1)]
    static let days = [WeeklyObjective(kind: .dailyDays, goal: 3), .init(kind: .dailyFirstTry, goal: 2), .init(kind: .dailyDays, goal: 5)]
    static let others = [WeeklyObjective(kind: .findPeople, goal: 2), .init(kind: .checkAlibi, goal: 1), .init(kind: .threeStars, goal: 1),
                         .init(kind: .threeModes, goal: 1), .init(kind: .findPeople, goal: 3)]

    public static func of(week: Int) -> [WeeklyObjective] {
        [investigations, days, others].map { $0[DayStamp.mod(week, $0.count)] }
    }

    /// Counted from the events of that week only.
    public func value(in career: Career, week: Int, calendar: Calendar) -> Int {
        let events = career.events.filter { DayStamp($0.date, calendar: calendar).week == week }
        func successes(_ mode: CareerEvent.Mode, _ test: (CareerEvent) -> Bool = { _ in true }) -> Int {
            Set(events.filter { $0.mode == mode && $0.success && test($0) }.map(\.id)).count
        }
        let value = switch kind {
        case .solveCases: successes(.investigation)
        case .solveWithoutHelp: successes(.investigation, \.clean)
        case .highMark: successes(.investigation) { ($0.mark ?? 0) >= Self.highMark }
        case .checkAlibi: successes(.alibi)
        case .dailyDays: career.playedDays.filter { $0.week == week }.count
        case .dailyFirstTry: successes(.daily, \.clean)
        case .findPeople: successes(.search)
        case .threeStars: successes(.search) { ($0.mark ?? 0) >= SearchPlay.maxStars }
        case .threeModes: Set(events.map(\.mode)).count >= 3 ? 1 : 0
        }
        return min(goal, value)
    }

    /// The mark asked by `highMark`.
    public static let highMark = 85
}
