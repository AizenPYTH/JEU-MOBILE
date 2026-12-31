import Foundation
import Testing
import CaseEngine

@Suite("Career")
struct CareerTests {
    private var paris: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris")!
        return calendar
    }

    private func date(_ day: Int) -> Date { paris.date(from: DateComponents(year: 2027, month: 1, day: day, hour: 12))! }
    private func solved(_ id: String, day: Int = 5, mark: Int = 80, clean: Bool = false) -> CareerEvent {
        CareerEvent(mode: .investigation, id: id, date: date(day), success: true, mark: mark, clean: clean)
    }

    /// The ranks of the first versions stay at their thresholds: nobody goes down after the update.
    @Test func ranks() {
        #expect([0, 1, 2, 3, 4].map { Rank.forSolved($0) } == [.enqueteur, .inspecteur, .senior, .senior, .experimente])
        #expect(Rank.forSolved(24) == .divisionnaire && Rank.divisionnaire.nextThreshold == nil)
        #expect(Rank.allCases.map(\.threshold) == Rank.allCases.map(\.threshold).sorted())
        #expect(Rank.experimente.progress(solved: 4) == 0 && Rank.divisionnaire.progress(solved: 24) == 1)
        #expect(Rank.commandant.key == "commandant")
    }

    @Test func aNewPlayerHasNothingAndNoError() {
        let career = Career(events: [], today: DayStamp(index: 0))
        #expect(Distinction.earned(in: career).isEmpty && Distinction.closest(in: career) == nil)
        #expect(career.successRate(.investigation) == nil && career.averageMark == nil && career.bestStreak == 0)
        for d in Distinction.allCases { #expect(d.progress(in: career).goal >= 1) }
    }

    @Test func distinctions() {
        var career = Career(events: (1...5).map { solved("c\($0)", mark: $0 == 1 ? 100 : 70, clean: $0 == 2) },
                            playedDays: Set((0..<3).map { DayStamp(index: $0) }), today: DayStamp(index: 2),
                            totals: [.investigation: 24, .alibi: 10, .search: 24])
        #expect(Set(Distinction.earned(in: career)) == [.firstCase, .noHelp, .perfect, .fiveCases, .streak3])
        #expect(Distinction.closest(in: career) == .tenCases)
        // The same case again counts once.
        career.events += [solved("c1"), solved("c1")]
        #expect(career.solved(.investigation) == 5 && career.finished(.investigation) == 7)
    }

    @Test func streaks() {
        let days = Set([1, 2, 3, 7, 8, 9, 10, 20].map { DayStamp(index: $0) })
        #expect(DailyStreak.best(days) == 4 && DailyStreak.best([]) == 0)
        #expect(DayStamp(index: 0).week == 0 && DayStamp(index: 6).week == 0 && DayStamp(index: 7).week == 1 && DayStamp(index: -1).week == -1)
    }

    /// Every week has three different objectives, all of them possible, and only that week counts.
    @Test func weeklyObjectives() {
        for week in -10...200 {
            let three = WeeklyObjective.of(week: week)
            #expect(three.count == 3 && Set(three.map(\.kind)).count == 3 && three.allSatisfy { $0.goal >= 1 })
        }
        #expect(WeeklyObjective.of(week: 1) != WeeklyObjective.of(week: 2))
        let week = DayStamp(date(5), calendar: paris).week
        let career = Career(events: [solved("a", day: 5), solved("a", day: 6), solved("b", day: 12, mark: 90)],
                            playedDays: [DayStamp(index: 0), DayStamp(index: 1), DayStamp(index: 8)], today: DayStamp(index: 8))
        #expect(WeeklyObjective(kind: .solveCases, goal: 2).value(in: career, week: week, calendar: paris) == 1)
        #expect(WeeklyObjective(kind: .highMark, goal: 1).value(in: career, week: week, calendar: paris) == 0)
        #expect(WeeklyObjective(kind: .highMark, goal: 1).value(in: career, week: week + 1, calendar: paris) == 1)
        #expect(WeeklyObjective(kind: .dailyDays, goal: 3).value(in: career, week: week, calendar: paris) == 2)
    }
}
