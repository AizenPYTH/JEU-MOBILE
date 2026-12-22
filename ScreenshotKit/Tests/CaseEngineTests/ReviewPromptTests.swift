import Testing
import CaseEngine

@Suite("Review request")
struct ReviewPromptTests {
    @Test func onlyAfterTheSecondSolvedCase() {
        #expect(!ReviewPrompt.isDue(solvedCases: 1, justSolved: true, alreadyAsked: false))
        #expect(ReviewPrompt.isDue(solvedCases: 2, justSolved: true, alreadyAsked: false))
        #expect(ReviewPrompt.isDue(solvedCases: 5, justSolved: true, alreadyAsked: false))
    }

    @Test func neverAfterAFailureNorTwice() {
        #expect(!ReviewPrompt.isDue(solvedCases: 2, justSolved: false, alreadyAsked: false))
        #expect(!ReviewPrompt.isDue(solvedCases: 3, justSolved: true, alreadyAsked: true))
    }
}
