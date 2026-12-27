#if os(iOS)
import Foundation
import CaseEngine
import CaseLibrary

/// What the Bureau's card and the challenge's screen need for one day.
struct DailyToday {
    let day: DayStamp
    let number: Int
    let challenge: DailyChallenge
    var play: DailyPlay
    var streak: Int
    /// A challenge of the last week, played after its day: it adds nothing to the days in a row.
    var isLate = false
}

/// « L'affaire du jour » on this phone: today's attempt and the days played. No account, no server.
@MainActor
enum DailyStore {
    private struct Save: Codable {
        var play: DailyPlay?
        /// Days with a finished challenge.
        var played: Set<DayStamp> = []
        /// Attempts at the days before (absent before the 1.3): begun on their day, or caught up.
        var late: [DailyPlay]?

        func attempt(on day: DayStamp) -> DailyPlay? {
            play.flatMap { $0.day == day ? $0 : nil } ?? late?.first { $0.day == day }
        }

        /// Older attempts than the last week are of no use.
        mutating func keep(_ play: DailyPlay) {
            var all = (late ?? []).filter { $0.day != play.day }
            all.append(play)
            late = Array(all.sorted { $0.day < $1.day }.suffix(DailyCatchUp.daysBack * 2))
        }
    }

    private static let key = "conclude.daily"
    private static let catalog: DailyCatalog? = {
        guard let catalog = try? CaseLibrary.loadDaily(english: L10n.english), !catalog.challenges.isEmpty else { return nil }
        return catalog
    }()

    static func today(_ date: Date = .now) -> DailyToday? {
        guard let catalog else { return nil }
        let day = testDay ?? DayStamp(date, calendar: .current)
        let save = load()
        let play = save.attempt(on: day) ?? DailyPlay(day: day)
        return DailyToday(day: day, number: catalog.number(on: day), challenge: catalog.challenge(on: day), play: play,
                          streak: DailyStreak.count(save.played, today: day))
    }

    /// The challenges of the last week still to finish, the most recent first.
    static func missed(_ date: Date = .now) -> [DailyToday] {
        guard let catalog else { return [] }
        let save = load()
        let finished = save.played.union((save.late ?? []).filter(\.isOver).map(\.day))
        return DailyCatchUp.days(finished: finished, today: testDay ?? DayStamp(date, calendar: .current)).map { day in
            DailyToday(day: day, number: catalog.number(on: day), challenge: catalog.challenge(on: day),
                       play: save.attempt(on: day) ?? DailyPlay(day: day), streak: 0, isLate: true)
        }
    }

    /// Records an attempt; the streak it leaves (none for a day that is over: it is not made up for).
    static func record(_ item: DailyToday) -> Int {
        var save = load()
        if item.isLate {
            save.keep(item.play)
        } else {
            // A challenge begun on another day keeps its attempt.
            if let before = save.play, before.day != item.day, !before.isOver { save.keep(before) }
            save.play = item.play
            if item.play.isOver { save.played.insert(item.day) }
        }
        if let data = try? JSONEncoder().encode(save) { UserDefaults.standard.set(data, forKey: key) }
        return item.isLate ? 0 : DailyStreak.count(save.played, today: item.day)
    }

    static func reset() { UserDefaults.standard.removeObject(forKey: key) }

    private static func load() -> Save {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(Save.self, from: $0) } ?? Save()
    }

    /// UI tests: « -UITestDay <n> » plays the challenge of a given day.
    private static var testDay: DayStamp? {
        #if DEBUG
        guard UserDefaults.standard.object(forKey: "UITestDay") != nil else { return nil }
        return DayStamp(index: UserDefaults.standard.integer(forKey: "UITestDay"))
        #else
        return nil
        #endif
    }
}
#endif
