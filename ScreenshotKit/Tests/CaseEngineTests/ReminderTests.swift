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

    @Test func anOpenInvestigationComesFirst() {
        let plan = ReminderPlan.plan(left: date(10, 21), calendar: paris, paused: "case_001", waiting: "case_002")
        #expect(plan.map(\.subject) == [.paused(caseID: "case_001"), .paused(caseID: "case_001")])
        #expect(plan.map(\.day) == [1, 4])
        #expect(plan.map(\.isSecond) == [false, true])
    }

    @Test func thenTheNextCaseAndNothingWhenAllIsSolved() {
        let plan = ReminderPlan.plan(left: date(10, 21), calendar: paris, paused: nil, waiting: "case_002")
        #expect(plan.map(\.subject) == [.waiting(caseID: "case_002"), .waiting(caseID: "case_002")])
        #expect(ReminderPlan.plan(left: date(10, 21), calendar: paris, paused: nil, waiting: nil).isEmpty)
    }

    @Test func theDailyCaseFillsTheOtherDaysOfOneWeek() {
        let plan = ReminderPlan.plan(left: date(10, 21), calendar: paris, paused: "a", waiting: "b", daily: true)
        #expect(plan.map(\.day) == Array(1...7))
        #expect(plan.map(\.subject) == [.paused(caseID: "a"), .daily, .daily, .paused(caseID: "a"), .daily, .daily, .daily])
        let solved = ReminderPlan.plan(left: date(10, 21), calendar: paris, paused: nil, waiting: nil, daily: true)
        #expect(solved.count == 7 && solved.allSatisfy { $0.subject == .daily })
    }

    /// Early evening where the player is, never the same day, never two in a day, across a change of clocks.
    @Test func alwaysInTheEarlyEveningOneADayAtMost() {
        for left in [date(10, 0), date(10, 23), date(26, 12, month: 3)] {
            let plan = ReminderPlan.plan(left: left, calendar: paris, paused: "a", waiting: nil)
            #expect(plan.count == 2)
            for reminder in plan {
                let parts = paris.dateComponents([.hour, .minute], from: reminder.date)
                #expect(parts.hour == 18 && parts.minute == 30)
                #expect(!paris.isDate(reminder.date, inSameDayAs: left))
                #expect(reminder.date > left)
            }
            #expect(Set(plan.map(\.day)).count == plan.count)
        }
    }
}
