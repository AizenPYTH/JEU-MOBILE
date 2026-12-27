import Foundation
import Testing
import CaseEngine
import CaseLibrary

@Suite struct DailyTests {
    private let catalog = try! CaseLibrary.loadDaily()

    @Test func sixtyValidChallenges() {
        #expect(DailyValidator.validate(catalog) == [])
        let formats = Dictionary(grouping: catalog.challenges, by: \.format).mapValues(\.count)
        #expect(formats == [.lie: 30, .order: 15, .code: 15])
        #expect(Set(catalog.challenges.map(\.title)).count == 60)
    }

    /// Solved from the texts alone (`gen_daily.py --blind`), without the answers. A challenge whose
    /// text changes must be solved again.
    @Test func solvedWithoutTheAnswers() {
        let solved = [
            "d01": "d", "d02": "edabc", "d03": "c", "d04": "1946", "d05": "d", "d06": "bcdea", "d07": "d", "d08": "2741",
            "d09": "b", "d10": "deabc", "d11": "b", "d12": "1283", "d13": "c", "d14": "badec", "d15": "d", "d16": "1640",
            "d17": "a", "d18": "cabed", "d19": "b", "d20": "0715", "d21": "e", "d22": "bdeac", "d23": "a", "d24": "5863",
            "d25": "e", "d26": "debca", "d27": "e", "d28": "7564", "d29": "a", "d30": "badce", "d31": "e", "d32": "1302",
            "d33": "c", "d34": "bedac", "d35": "e", "d36": "6666", "d37": "d", "d38": "dbaec", "d39": "e", "d40": "0917",
            "d41": "b", "d42": "eadcb", "d43": "b", "d44": "2240", "d45": "a", "d46": "ecbda", "d47": "c", "d48": "2323",
            "d49": "c", "d50": "dabec", "d51": "a", "d52": "3010", "d53": "d", "d54": "ebacd", "d55": "e", "d56": "2004",
            "d57": "e", "d58": "dcbea", "d59": "c", "d60": "1908",
        ]
        #expect(catalog.challenges.filter { solved[$0.id] != $0.answer.joined() }.map(\.id) == [])
    }

    /// The right piece is not always in the same place.
    @Test func answersAreSpread() {
        let places = Dictionary(grouping: catalog.challenges.filter { $0.format == .lie }, by: { $0.answer[0] }).mapValues(\.count)
        #expect(places.count == 5 && places.values.allSatisfy { $0 <= 10 }, "\(places)")
    }

    /// Sixty days from a Monday show the sixty challenges, once each; each week ends on its hardest.
    @Test func everyChallengeInTurnHarderTowardsTheWeekend() {
        let days = (0..<420).map { DayStamp(index: $0 - 70) }
        for week in stride(from: 0, to: days.count, by: 7) {
            let levels = days[week..<week + 7].map { catalog.challenge(on: $0).level }
            #expect(levels == levels.sorted())
            #expect(Set(days[week..<week + 7].map { catalog.challenge(on: $0).id }).count == 7)
        }
        // 420 days = 7 times the list.
        let counts = Dictionary(grouping: days, by: { catalog.challenge(on: $0).id }).mapValues(\.count)
        #expect(counts.count == 60 && counts.values.allSatisfy { $0 == 7 })
        #expect(catalog.number(on: DayStamp(index: 0)) == 1 && catalog.number(on: DayStamp(index: 60)) == 1)
    }

    @Test func theDayIsTheLocalDate() throws {
        var paris = Calendar(identifier: .gregorian)
        paris.timeZone = try #require(TimeZone(identifier: "Europe/Paris"))
        var tokyo = paris
        tokyo.timeZone = try #require(TimeZone(identifier: "Asia/Tokyo"))
        let monday = try #require(paris.date(from: DateComponents(year: 2027, month: 1, day: 4, hour: 23, minute: 59)))
        #expect(DayStamp(monday, calendar: paris).index == 0)
        #expect(DayStamp(monday.addingTimeInterval(60), calendar: paris).index == 1)
        #expect(DayStamp(monday, calendar: tokyo).index == 1)
        // Through both changes of clocks, one day at a time.
        var last = -1
        for day in 0..<366 {
            let noon = try #require(paris.date(byAdding: .day, value: day, to: monday))
            let index = DayStamp(noon, calendar: paris).index
            #expect(index == last + 1)
            last = index
        }
        // Another calendar on the phone does not change the day.
        var buddhist = Calendar(identifier: .buddhist)
        buddhist.timeZone = paris.timeZone
        #expect(DayStamp(monday, calendar: buddhist).index == 0)
    }

    @Test func twoTriesThenTheExplanation() throws {
        let day = DayStamp(index: 3)
        let order = try #require(catalog.challenges.first { $0.format == .order })
        var play = DailyPlay(day: day)
        let answered1 = play.answer(["a"], to: order)
        #expect(!answered1)
        #expect(play.triesLeft == 2)
        let answered2 = play.answer(order.answer.reversed(), to: order)
        #expect(answered2)
        // The same wrong answer again costs nothing.
        let answered3 = play.answer(order.answer.reversed(), to: order)
        #expect(!answered3)
        #expect(play.triesLeft == 1 && !play.isOver && play.wellPlaced(in: order) == 1)
        let answered4 = play.answer(order.answer, to: order)
        #expect(answered4)
        #expect(play.solved && play.isOver && play.triesLeft == 0)
        let answered5 = play.answer(order.answer, to: order)
        #expect(!answered5)

        let lie = try #require(catalog.challenges.first { $0.format == .lie })
        var missed = DailyPlay(day: day)
        for piece in lie.pieces where piece.id != lie.answer[0] { missed.answer([piece.id], to: lie) }
        #expect(missed.answers.count == 2 && missed.isOver && !missed.solved && missed.wellPlaced(in: lie) == nil)
    }

    @Test func streak() {
        let played = Set([1, 2, 3, 5, 6].map { DayStamp(index: $0) })
        #expect(DailyStreak.count(played, today: DayStamp(index: 6)) == 2)
        // Today not played yet: yesterday's streak still stands.
        #expect(DailyStreak.count(played, today: DayStamp(index: 7)) == 2)
        #expect(DailyStreak.count(played, today: DayStamp(index: 8)) == 0)
        #expect(DailyStreak.count([], today: DayStamp(index: 1)) == 0)
    }

    /// The last week can be caught up, without ever changing the days in a row.
    @Test func catchUp() {
        let today = DayStamp(index: 10)
        #expect(DailyCatchUp.days(finished: [], today: today).map(\.index) == [9, 8, 7, 6, 5, 4])
        #expect(DailyCatchUp.days(finished: [DayStamp(index: 9), DayStamp(index: 5), today], today: today).map(\.index) == [8, 7, 6, 4])
        // A week never offers the same challenge twice.
        let week = [today] + DailyCatchUp.days(finished: [], today: today)
        #expect(Set(week.map { catalog.challenge(on: $0).id }).count == 7)
    }
}
