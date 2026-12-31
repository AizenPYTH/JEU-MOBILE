import Foundation
import Testing
import CaseEngine

@Suite("Review request")
struct ReviewPromptTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func moment(_ solved: Int, mark: Int? = 60, justSolved: Bool = true, rank: Bool = false) -> ReviewPrompt.Moment {
        var m = ReviewPrompt.Moment()
        m.solvedCases = solved
        m.mark = mark
        m.justSolved = justSolved
        m.newRank = rank
        return m
    }

    @Test func afterSomethingGood() {
        // The first case solved, whatever its mark (a rank and a distinction come with it), as since the 1.3.
        #expect(ReviewPrompt.isDue(moment(1), lastAsked: nil, now: now))
        #expect(ReviewPrompt.isDue(moment(1, mark: 90), lastAsked: nil, now: now))
        #expect(ReviewPrompt.isDue(moment(2), lastAsked: nil, now: now))
        var daily = ReviewPrompt.Moment()
        daily.streak = 5
        #expect(ReviewPrompt.isDue(daily, lastAsked: nil, now: now))
        daily.streak = 6
        #expect(!ReviewPrompt.isDue(daily, lastAsked: nil, now: now))
    }

    @Test func neverAfterAFailureNorTooOften() {
        #expect(!ReviewPrompt.isDue(moment(4, mark: 95, justSolved: false), lastAsked: nil, now: now))
        #expect(!ReviewPrompt.isDue(moment(4, mark: 95), lastAsked: now.addingTimeInterval(-59 * 86_400), now: now))
        #expect(ReviewPrompt.isDue(moment(4, mark: 95), lastAsked: now.addingTimeInterval(-61 * 86_400), now: now))
        #expect(!ReviewPrompt.isDue(moment(4), lastAsked: now.addingTimeInterval(-61 * 86_400), now: now))
        #expect(ReviewPrompt.isDue(moment(4, rank: true), lastAsked: now.addingTimeInterval(-61 * 86_400), now: now))
    }
}
