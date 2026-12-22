import Testing
@testable import CaseEngine

@Suite("Thank-you screen")
struct GameCompletionTests {
    private let cases: Set<String> = ["a", "b", "c"]

    @Test func shownWhenTheLastOpenCaseIsSolvedInAnyOrder() {
        #expect(GameCompletion.thanksDue(cases: cases, solved: ["a", "b", "c"], justSolved: "a", alreadyShown: false))
        #expect(GameCompletion.thanksDue(cases: cases, solved: ["a", "b", "c", "alibi"], justSolved: "c", alreadyShown: false))
    }

    @Test func notWhileACaseIsOpenNorAfterAFailureNorTwice() {
        #expect(!GameCompletion.thanksDue(cases: cases, solved: ["a", "c"], justSolved: "c", alreadyShown: false))
        #expect(!GameCompletion.thanksDue(cases: cases, solved: cases, justSolved: nil, alreadyShown: false))
        #expect(!GameCompletion.thanksDue(cases: cases, solved: cases, justSolved: "c", alreadyShown: true))
        #expect(!GameCompletion.thanksDue(cases: cases, solved: cases, justSolved: "alibi", alreadyShown: false))
    }
}
