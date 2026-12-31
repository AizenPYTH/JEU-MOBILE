import Foundation
import Testing
import CaseEngine

@Suite("Reminders")
struct ReminderTests {
    private var paris: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris")!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int, month: Int = 1) -> Date {
        paris.date(from: DateComponents(year: 2027, month: month, day: day, hour: hour))!
    }

    private func plan(_ left: Date, _ change: (inout ReminderPlan.Situation) -> Void) -> [Reminder] {
        var situation = ReminderPlan.Situation()
        change(&situation)
        return ReminderPlan.plan(left: left, calendar: paris, situation: situation)
    }

    @Test func anOpenInvestigationComesFirst() {
        let plan = plan(date(10, 21)) { $0.paused = "case_001"; $0.waiting = "case_002" }
        #expect(plan.map(\.subject) == [.paused(caseID: "case_001"), .paused(caseID: "case_001"), .away, .away])
        #expect(plan.map(\.day) == [1, 4, 14, 30])
    }

    @Test func thenTheNextCaseAndOnlyTheComebackWhenAllIsSolved() {
        let next = plan(date(10, 21)) { $0.waiting = "case_002" }
        #expect(next.map(\.subject) == [.waiting(caseID: "case_002"), .waiting(caseID: "case_002"), .away, .away])
        #expect(plan(date(10, 21)) { _ in }.map(\.subject) == [.away, .away])
    }

    @Test func theDailyCaseFillsTheOtherDaysOfOneWeek() {
        let plan = plan(date(10, 21)) { $0.paused = "a"; $0.waiting = "b"; $0.daily = true }
        #expect(plan.map(\.day) == Array(1...7) + [14, 30])
        #expect(plan.prefix(7).map(\.subject) == [.paused(caseID: "a"), .daily, .daily, .paused(caseID: "a"), .daily, .daily, .daily])
        // Never the same words two days in a row.
        for (a, b) in zip(plan, plan.dropFirst()) where a.subject == b.subject { #expect(a.variant != b.variant) }
    }

    /// A busy player hears of different things; only true ones.
    @Test func everySubjectFindsItsDay() {
        // Monday 11 January 2027.
        let plan = plan(date(11, 12)) {
            $0.daily = true; $0.dailyDone = true; $0.streak = 4; $0.waiting = "b"; $0.newCases = 10
            $0.rankLeft = 1; $0.distinction = .tenCases; $0.search = "s101"; $0.weekLeft = 2
        }
        #expect(plan.prefix(7).map(\.subject) == [.streak(days: 4), .news(count: 10), .rank(left: 1), .daily, .search(levelID: "s101"),
                                                  .distinction(.tenCases), .waiting(caseID: "b")])
        // Left on a Friday: Sunday asks for what the week still lacks.
        let friday = self.plan(date(15, 12)) { $0.weekLeft = 2; $0.daily = true }
        #expect(friday.first { $0.day == 2 }?.subject == .week(left: 2))
    }

    /// Tonight, only to save a streak, and never less than two hours after the visit.
    @Test func theStreakIsProtectedTheSameEvening() {
        let morning = plan(date(10, 9)) { $0.daily = true; $0.streak = 3 }
        #expect(morning.first?.day == 0 && morning.first?.subject == .streak(days: 3))
        #expect(paris.component(.hour, from: morning[0].date) == 20)
        #expect(plan(date(10, 19)) { $0.daily = true; $0.streak = 3 }.first?.day == 1)
        #expect(plan(date(10, 9)) { $0.daily = true; $0.streak = 3; $0.dailyDone = true }.first?.day == 1)
        #expect(plan(date(10, 9)) { $0.daily = true; $0.streak = 1 }.first?.day == 1)
    }

    @Test func atTheUsualHourOneADayAtMost() {
        #expect(ReminderPlan.usualHour([]) == 18 && ReminderPlan.usualHour([8, 8]) == 18)
        #expect(ReminderPlan.usualHour([12, 13, 22]) == 13)
        #expect(ReminderPlan.usualHour([2, 3, 4]) == 11 && ReminderPlan.usualHour([23, 23, 22]) == 20)
        for left in [date(10, 0), date(10, 23), date(26, 12, month: 3)] {
            let plan = plan(left) { $0.paused = "a"; $0.daily = true; $0.hours = [19, 19, 19] }
            for reminder in plan {
                let parts = paris.dateComponents([.hour, .minute], from: reminder.date)
                #expect(parts.hour == 19 && parts.minute == 30)
                #expect(!paris.isDate(reminder.date, inSameDayAs: left) && reminder.date > left)
            }
            #expect(Set(plan.map(\.day)).count == plan.count)
        }
    }

    @Test func eachCategoryCanBeTurnedOff() {
        for category in ReminderCategory.allCases {
            let plan = plan(date(11, 9)) {
                $0.daily = true; $0.streak = 4; $0.waiting = "b"; $0.newCases = 10; $0.rankLeft = 1; $0.distinction = .tenCases
                $0.search = "s"; $0.weekLeft = 2; $0.allowed.remove(category)
            }
            #expect(!plan.isEmpty && plan.allSatisfy { $0.subject.category != category })
        }
        #expect(plan(date(11, 9)) { $0.daily = true; $0.allowed = [] }.isEmpty)
    }

    @Test func theExplanationIsRare() {
        let now = date(20, 12)
        func page(undecided: Bool = false, refused: Bool = false, wanted: Bool = true, finished: Int = 1, shown: Int = 0,
                  last: Date? = nil) -> ReminderOffer.Page? {
            ReminderOffer.page(undecided: undecided, refused: refused, wanted: wanted, finished: finished, shown: shown, last: last, now: now)
        }
        #expect(page(undecided: true) == .ask)
        #expect(page(undecided: true, finished: 0) == nil && page(undecided: true, wanted: false) == nil && page() == nil)
        #expect(page(refused: true, finished: 2) == nil && page(refused: true, finished: 3) == .settings)
        #expect(page(refused: true, finished: 5, shown: 1, last: date(1, 12)) == nil)
        #expect(page(refused: true, finished: 6, shown: 1, last: date(1, 12)) == .settings)
        #expect(page(refused: true, finished: 6, shown: 1, last: date(10, 12)) == nil)
        #expect(page(refused: true, finished: 99, shown: 3, last: date(1, 12, month: 1)) == nil)
    }
}
