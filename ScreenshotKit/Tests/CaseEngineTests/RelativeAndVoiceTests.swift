import Foundation
import Testing
@testable import CaseEngine

@Suite("The relative and voice messages")
struct RelativeAndVoiceTests {
    private static let voiceRef = ItemRef(.message, "l3")
    private static let lucas = ItemRef(.message, "l4")

    private static var file: CaseFile {
        var file = Fixtures.caseFile
        file.devices[0].conversations[0].messages[2].voice = VoiceNote(seconds: 5)
        file.relative = Relative(
            name: "Nathalie Moreau", relation: "Mère d'Alex", afterSeconds: 20, intro: "Bonsoir.",
            questions: (1...4).map { n in
                RelativeQuestion(id: "q\(n)", text: "Question \(n) ?", accepts: [lucas], reaction: "Merci \(n).", otherwise: "Je ne vois pas \(n).")
            },
            closing: "Merci pour tout.")
        return file
    }

    private static func start(_ file: CaseFile = file) -> (Investigation, ManualClock) {
        let clock = ManualClock()
        let game = Investigation(caseFile: file, rules: Fixtures.rules, clock: clock)
        game.start()
        return (game, clock)
    }

    private static func wait(_ seconds: Int, _ game: Investigation, _ clock: ManualClock) {
        for _ in 0..<seconds { clock.advance(by: 1); game.tick() }
    }

    @Test func aVoiceMessageSaysNothingUntilHeardAndCostsTimeOnce() {
        let (game, _) = Self.start()
        func shown() -> String? { game.visibleMessages(in: "c_lucas").first { $0.id == "l3" }?.message.text }
        game.markSeen(Self.voiceRef)
        #expect(!game.seen.contains(Self.voiceRef))
        #expect(shown() == nil)
        #expect(!game.search("parti").contains { $0.id == "l3" })
        let before = game.penaltySeconds
        game.listen(to: "l3")
        game.listen(to: "l3")
        #expect(game.penaltySeconds - before == Double(Fixtures.rules.timeCosts.listenVoice))
        #expect(shown() == "T'es parti où ?")
        #expect(game.seen.contains(Self.voiceRef))
    }

    @Test func filingAnUnheardVoiceDoesNotFindItsEvidence() {
        let (game, _) = Self.start()
        game.togglePin(Self.voiceRef)
        #expect(!game.foundEvidence.contains { $0.id == "ev_lucas" })
        game.listen(to: "l3")
        #expect(game.foundEvidence.contains { $0.id == "ev_lucas" })
    }

    @Test func theRelativeWritesLaterThenAsksOneQuestionAtATime() {
        let (game, clock) = Self.start()
        #expect(game.relativeThread.isEmpty)
        #expect(game.openQuestion == nil)
        Self.wait(20, game, clock)
        #expect(game.drainEvents().filter { $0 == .relativeWrote }.count == 1)
        #expect(game.relativeThread.map(\.content) == [.text("Bonsoir."), .text("Question 1 ?")])
        #expect(game.unreadRelativeLines == 2)
        game.markRelativeRead()
        #expect(game.unreadRelativeLines == 0)
        // Only a piece of the Carnet can be shown.
        #expect(!game.answerRelative(with: Self.lucas))
        game.togglePin(ItemRef(.message, "l2"))
        game.togglePin(Self.lucas)
        #expect(game.answerRelative(with: ItemRef(.message, "l2")))
        #expect(game.openQuestion?.id == "q1")
        #expect(!game.answerRelative(with: ItemRef(.message, "l2")))
        #expect(game.answerRelative(with: Self.lucas))
        #expect(game.openQuestion?.id == "q2")
        for _ in 0..<3 { #expect(game.skipRelativeQuestion()) }
        #expect(game.openQuestion == nil)
        #expect(game.relativeThread.last?.content == .text("Merci pour tout."))
    }

    @Test func answeringCostsNothingAndDoesNotChangeTheMark() {
        func score(answering: Bool) -> (Int?, Double) {
            let (game, clock) = Self.start()
            Self.wait(20, game, clock)
            game.togglePin(Self.lucas)
            let spent = game.elapsedSeconds
            if answering { while game.openQuestion != nil { game.answerRelative(with: Self.lucas) } }
            return (game.accuse("s_emma")?.score, game.elapsedSeconds - spent)
        }
        let (with, cost) = score(answering: true)
        #expect(with == score(answering: false).0)
        #expect(cost == 0)
    }

    @Test func theConversationIsSaved() throws {
        let (game, clock) = Self.start()
        Self.wait(20, game, clock)
        game.skipRelativeQuestion()
        game.markRelativeRead()
        let saved = try #require(game.snapshot())
        let copy = try JSONDecoder().decode(InvestigationSnapshot.self, from: JSONEncoder().encode(saved))
        let back = try #require(Investigation(restoring: copy, caseFile: Self.file, rules: Fixtures.rules, clock: ManualClock()))
        #expect(back.relativeThread == game.relativeThread)
        #expect(back.unreadRelativeLines == 0)
        #expect(!back.drainEvents().contains(.relativeWrote))
    }

    @Test func theValidatorProtectsTheSolution() {
        func issues(_ change: (inout CaseFile) -> Void) -> [String] {
            var copy = Self.file
            change(&copy)
            return CaseValidator.validate(copy).map(\.message)
        }
        #expect(!issues { _ in }.contains { $0.contains("relative") || $0.contains("voice") })
        #expect(issues { $0.relative?.questions[0].reaction = "C'est Emma !" }.contains { $0.contains("names the culprit") })
        #expect(issues { $0.relative?.questions[0].accepts = [ItemRef(.note, "nope")] }.contains { $0.contains("accepts unknown") })
        #expect(issues { $0.relative?.questions.removeLast() }.contains { $0.contains("4 to 6") })
        #expect(issues { $0.relative?.contact = "emma" }.contains { $0.contains("is the culprit") })
        #expect(issues { $0.relative?.lie = RelativeLie(question: "q1", proof: [ItemRef(.note, "n1")]) }.contains { $0.contains("cannot be proved") })
        #expect(issues { $0.devices[0].conversations[0].messages[2].text = nil }.contains { $0.contains("no transcript") })
    }
}
