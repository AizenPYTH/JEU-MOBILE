#if os(iOS)
import Foundation
import CaseEngine

/// The career on this phone: everything finished, whatever the mode; the distinctions with their dates; the
/// weeks accomplished. Built from what the game already keeps: after an update, nothing starts from zero.
@MainActor
enum CareerStore {
    private struct Save: Codable {
        /// Distinction → when it was earned.
        var earned: [String: Date] = [:]
        var weeks: Set<Int> = []
        /// Hours at which the game was opened, the last ones.
        var hours: [Int]?
        /// The last rank shown to the player.
        var rank: Int?
    }

    private static let key = "conclude.career"

    static func career(cases: [CaseFile]) -> Career {
        let attempts = ProgressStore.attempts()
        let alibis = Set(cases.filter(\.isAlibi).map(\.id))
        let mains = Set(cases.filter(\.isMainInvestigation).map(\.id))
        var events = attempts.filter { alibis.contains($0.caseID) || mains.contains($0.caseID) }.map { a in
            CareerEvent(mode: alibis.contains(a.caseID) ? .alibi : .investigation, id: a.caseID, date: a.date, success: a.solved,
                        mark: a.ranked ? a.score : nil, clean: a.solved && a.ranked && a.hintsUsed == 0,
                        thorough: a.total > 0 && a.found == a.total, confessed: a.confrontation == .full)
        }
        events += DailyStore.results().map {
            CareerEvent(mode: .daily, id: "\($0.day.index)", date: $0.date, success: $0.solved, clean: $0.solved && $0.tries == 1)
        }
        let search = SearchStore.load()
        events += search.log.map {
            CareerEvent(mode: .search, id: $0.level, date: $0.date, success: $0.stars > 0, mark: $0.stars, clean: $0.stars >= 2)
        }
        return Career(events: events, playedDays: DailyStore.playedDays(), today: DailyStore.day(),
                      totals: [.investigation: mains.count, .alibi: alibis.count, .search: SearchStore.catalog?.levels.count ?? 0],
                      searchStars: search.stars, weeksDone: load().weeks)
    }

    /// What was just earned: noted with its date. Someone who already played before the distinctions had
    /// dates finds theirs in the file, without a fanfare.
    static func update(cases: [CaseFile]) -> (career: Career, new: [Distinction], rank: Rank?) {
        let first = UserDefaults.standard.object(forKey: key) == nil
        var save = load()
        var career = career(cases: cases)
        let week = career.today.week
        if !save.weeks.contains(week),
           WeeklyObjective.of(week: week).allSatisfy({ $0.value(in: career, week: week, calendar: .current) >= $0.goal }) {
            save.weeks.insert(week)
            career.weeksDone = save.weeks
        }
        let new = Distinction.earned(in: career).filter { save.earned[$0.rawValue] == nil }
        for distinction in new { save.earned[distinction.rawValue] = first ? (career.events.last?.date ?? .now) : .now }
        let promoted = !first && career.rank.rawValue > (save.rank ?? 0) ? career.rank : nil
        save.rank = max(save.rank ?? 0, career.rank.rawValue)
        store(save)
        return (career, first && career.events.count > 1 ? [] : new, promoted)
    }

    /// Kept for good, whatever a later version adds.
    static func earnedDates() -> [Distinction: Date] {
        var result: [Distinction: Date] = [:]
        for (raw, date) in load().earned { if let d = Distinction(rawValue: raw) { result[d] = date } }
        return result
    }

    static var hours: [Int] { load().hours ?? [] }

    static func noteOpening(_ date: Date = .now) {
        var save = load()
        save.hours = Array(((save.hours ?? []) + [Calendar.current.component(.hour, from: date)]).suffix(15))
        // Before the first distinction, only the hours: `update` still knows it was never called.
        if UserDefaults.standard.object(forKey: key) != nil { store(save) }
    }

    static func reset() { UserDefaults.standard.removeObject(forKey: key) }

    private static func load() -> Save {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(Save.self, from: $0) } ?? Save()
    }

    private static func store(_ save: Save) {
        if let data = try? JSONEncoder().encode(save) { UserDefaults.standard.set(data, forKey: key) }
    }
}

extension Distinction {
    var title: String { L10n.t("distinction.\(rawValue).title") }
    var detail: String { L10n.t("distinction.\(rawValue).detail") }

    var symbol: String {
        switch self {
        case .firstCase: "folder.fill"
        case .noHelp: "hand.raised.fill"
        case .perfect: "scope"
        case .thorough: "magnifyingglass"
        case .fiveCases, .tenCases: "folder.badge.plus"
        case .everyCase: "archivebox.fill"
        case .confession, .fiveConfessions: "quote.bubble.fill"
        case .firstAlibi, .everyAlibi: "clock.badge.checkmark.fill"
        case .firstSearch, .tenSearches: "mappin.and.ellipse"
        case .everySearch: "map.fill"
        case .fifteenPerfectSearches: "star.fill"
        case .streak3, .streak7, .streak30: "flame.fill"
        case .tenDailies, .fiftyDailies: "calendar"
        case .fiveFirstTries: "bolt.fill"
        case .firstWeek, .fourWeeks: "checklist"
        case .everyMode: "square.grid.2x2.fill"
        }
    }
}

extension WeeklyObjective {
    var title: String { L10n.f("week.\(kind.rawValue)", goal) }
}

extension Rank {
    var title: String { L10n.t("rank.\(key)") }
    /// The rank as it applies to the investigator: « INSPECTRICE » for Élise, « INSPECTEUR » for
    /// Vincent (the Bureau's greeting, the BEN card).
    func title(feminine: Bool) -> String { L10n.t(feminine ? "rank.\(key)F" : "rank.\(key)") }
}
#endif
