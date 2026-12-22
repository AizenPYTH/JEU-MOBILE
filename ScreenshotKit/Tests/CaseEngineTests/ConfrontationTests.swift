import Foundation
import Testing
@testable import CaseEngine

@Suite("Confrontation")
struct ConfrontationTests {
    private static func reply(_ text: String) -> ConfrontationReply { ConfrontationReply(gesture: "Un temps.", text: text) }

    private static func script(_ suspect: SuspectID, _ pieces: [ItemRef]) -> Confrontation {
        Confrontation(suspect: suspect, opening: reply("Bonjour."),
                      statements: pieces.enumerated().map { i, piece in
                          ConfrontationStatement(id: "\(suspect)_\(i)", statement: reply("Je dis."), pieces: [piece],
                                                 reaction: reply("Euh."), otherwise: reply("Voilà."), unchallenged: reply("Bien."))
                      },
                      lawyer: reply("Un avocat."), closing: reply("C'est tout."),
                      afterwards: .init(full: "Tout.", partial: "Un peu.", silent: "Rien."))
    }

    private func game(duration: Int = 300) -> (Investigation, ManualClock) {
        var file = Fixtures.caseFile
        file.durationSeconds = duration
        let pieces = [ItemRef(.message, "l3"), ItemRef(.photoInfo, "p1"), ItemRef(.call, "k1")]
        file.confrontations = [Self.script("s_lucas", pieces), Self.script("s_emma", pieces)]
        let clock = ManualClock(start: Date(timeIntervalSince1970: 1_000_000))
        let game = Investigation(caseFile: file, rules: Fixtures.rules, clock: clock)
        game.start()
        return (game, clock)
    }

    private func pinAll(_ game: Investigation) {
        for ref in [ItemRef(.message, "l3"), ItemRef(.photo, "p1"), ItemRef(.call, "k1"), ItemRef(.note, "n1"), ItemRef(.message, "l1")] { game.togglePin(ref) }
    }

    @Test func theClockIsStopped() {
        let (game, clock) = game()
        game.requestAccusation()
        let before = game.remainingSeconds
        #expect(game.confront("s_emma"))
        clock.advance(by: 60); game.tick()
        #expect(game.remainingSeconds == before)
        #expect(game.phase == .confronting)
    }

    @Test func threeRightPiecesAreAFullConfession() {
        let (game, _) = game()
        pinAll(game)
        game.confront("s_emma")
        // A photo filed from the library answers for its analysis.
        for ref in [ItemRef(.message, "l3"), ItemRef(.photo, "p1"), ItemRef(.call, "k1")] { #expect(game.answerStatement(with: ref)) }
        #expect(game.confrontationOutcome == .full)
        let verdict = game.maintainAccusation()
        #expect(verdict?.isCorrect == true && verdict?.confrontation == .full)
    }

    @Test func twoWrongPiecesAndTheyAskForALawyer() {
        let (game, _) = game()
        pinAll(game)
        game.confront("s_emma")
        game.answerStatement(with: ItemRef(.note, "n1"))
        #expect(!game.hasAskedForLawyer && !game.isConfrontationOver)
        game.answerStatement(with: ItemRef(.message, "l1"))
        #expect(game.hasAskedForLawyer && game.isConfrontationOver && game.openStatement == nil)
        #expect(game.confrontationOutcome == .silent)
        #expect(!game.answerStatement(with: ItemRef(.call, "k1")))
    }

    @Test func anEmptyCarnetCanLetEverythingGo() {
        let (game, _) = game()
        game.confront("s_lucas")
        #expect(!game.answerStatement(with: ItemRef(.message, "l3"))) // not in the Carnet
        for _ in 0..<3 { #expect(game.answerStatement(with: nil)) }
        #expect(game.confrontationOutcome == .silent)
        #expect(game.maintainAccusation()?.isCorrect == false)
    }

    @Test func oneRightPieceIsAPartialConfession() {
        let (game, _) = game()
        pinAll(game)
        game.confront("s_emma")
        game.answerStatement(with: ItemRef(.message, "l3"))
        game.answerStatement(with: ItemRef(.note, "n1"))
        game.answerStatement(with: nil)
        #expect(game.confrontationOutcome == .partial)
    }

    @Test func theFileIsReopenedOnlyOnce() {
        let (game, clock) = game()
        game.confront("s_lucas")
        #expect(!game.returnToFile()) // not before the end of the exchange
        for _ in 0..<3 { game.answerStatement(with: nil) }
        let left = game.remainingSeconds
        #expect(game.canReturnToFile && game.returnToFile())
        #expect(game.phase == .investigating && game.confrontation == nil && game.remainingSeconds == left)
        clock.advance(by: 1); game.tick()
        #expect(game.remainingSeconds < left)
        game.confront("s_emma")
        for _ in 0..<3 { game.answerStatement(with: nil) }
        #expect(!game.canReturnToFile && !game.returnToFile())
        #expect(game.maintainAccusation() != nil)
    }

    @Test func noWayBackOnceTheTimeIsOut() {
        let (game, clock) = game(duration: 2)
        clock.advance(by: 2); game.tick()
        #expect(game.phase == .accusing)
        game.confront("s_emma")
        for _ in 0..<3 { game.answerStatement(with: nil) }
        #expect(!game.canReturnToFile)
    }

    /// The mark is the same with a full confession, a lawyer, or no confrontation at all.
    @Test func theMarkDoesNotChange() {
        func score(_ pieces: [ItemRef?]?) -> Int? {
            let (game, _) = game()
            pinAll(game)
            guard let pieces else { return game.accuse("s_emma")?.score }
            game.confront("s_emma")
            for piece in pieces { game.answerStatement(with: piece) }
            return game.maintainAccusation()?.score
        }
        let plain = score(nil)
        #expect(score([ItemRef(.message, "l3"), ItemRef(.photo, "p1"), ItemRef(.call, "k1")]) == plain)
        #expect(score([ItemRef(.note, "n1"), ItemRef(.message, "l1")]) == plain)
        #expect(score([nil, nil, nil]) == plain)
    }

    @Test func itSurvivesLeavingTheApp() throws {
        let (game, clock) = game()
        pinAll(game)
        game.confront("s_emma")
        game.answerStatement(with: ItemRef(.message, "l3"))
        let snapshot = try #require(game.snapshot())
        let data = try JSONEncoder().encode(snapshot)
        let saved = try JSONDecoder().decode(InvestigationSnapshot.self, from: data)
        let back = try #require(Investigation(restoring: saved, caseFile: game.caseFile, rules: Fixtures.rules, clock: clock))
        #expect(back.phase == .confronting && back.confrontation == game.confrontation)
        #expect(back.openStatement?.id == "s_emma_1")
    }

    /// A game saved by the 1.0 has none of the new fields.
    @Test func aSaveOfTheFirstVersionStillOpens() throws {
        let (game, clock) = game()
        pinAll(game)
        let snapshot = try #require(game.snapshot())
        let data = try JSONEncoder().encode(snapshot)
        var json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        json["confrontation"] = nil
        json["hasReturnedToFile"] = nil
        let saved = try JSONDecoder().decode(InvestigationSnapshot.self, from: JSONSerialization.data(withJSONObject: json))
        let back = try #require(Investigation(restoring: saved, caseFile: game.caseFile, rules: Fixtures.rules, clock: clock))
        #expect(back.phase == .investigating && back.notebook.count == 5 && !back.hasReturnedToFile)
    }

    @Test func theValidatorWantsTheSameStagingForEveryone() {
        let (game, _) = game()
        var file = game.caseFile
        #expect(!CaseValidator.validate(file).contains { $0.message.contains("confrontation") })
        file.confrontations?[0].statements.removeLast()
        file.confrontations?[1].opening.gesture = "Elle ment."
        let messages = CaseValidator.validate(file).map(\.message)
        #expect(messages.contains { $0.contains("needs 3 statements") })
        #expect(messages.contains { $0.contains("judges") })
        file.confrontations?.removeLast()
        #expect(CaseValidator.validate(file).contains { $0.message.contains("every suspect") })
    }
}
