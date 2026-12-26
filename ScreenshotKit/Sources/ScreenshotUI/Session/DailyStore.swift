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
}

/// « L'affaire du jour » on this phone: today's attempt and the days played. No account, no server.
@MainActor
enum DailyStore {
    private struct Save: Codable {
        var play: DailyPlay?
        /// Days with a finished challenge.
        var played: Set<DayStamp> = []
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
        let play = save.play.flatMap { $0.day == day ? $0 : nil } ?? DailyPlay(day: day)
        return DailyToday(day: day, number: catalog.number(on: day), challenge: catalog.challenge(on: day), play: play,
                          streak: DailyStreak.count(save.played, today: day))
    }

    /// Records an attempt; the streak it leaves.
    static func record(_ play: DailyPlay) -> Int {
        var save = load()
        save.play = play
        if play.isOver { save.played.insert(play.day) }
        if let data = try? JSONEncoder().encode(save) { UserDefaults.standard.set(data, forKey: key) }
        return DailyStreak.count(save.played, today: play.day)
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
