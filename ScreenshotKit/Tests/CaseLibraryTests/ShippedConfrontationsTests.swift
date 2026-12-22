import Foundation
import Testing
import CaseEngine
import CaseLibrary

/// The confrontations shipped with the investigations (their form is checked by the validator).
@Suite("Shipped confrontations")
struct ShippedConfrontationsTests {
    private func games() throws -> [CaseFile] { try CaseLibrary.loadCases().filter(\.isMainInvestigation) }

    @Test func everySuspectOfEveryInvestigationHasOne() throws {
        for file in try games() {
            #expect(Set(file.confrontations?.map(\.suspect) ?? []) == Set(file.suspects.map(\.id)), "\(file.id)")
        }
    }

    /// Everyone can be played three ways, to the verdict, from what the phone really shows.
    @Test func everyConfrontationEndsThreeWays() throws {
        let rules = try CaseLibrary.loadRules()
        for file in try games() {
            for script in file.confrontations ?? [] {
                let right = script.statements.compactMap(\.pieces.first)
                let accepted = Set(script.statements.flatMap(\.pieces))
                let wrong = try #require(file.devices[0].notes.map { ItemRef(.note, $0.id) }.first { !accepted.contains($0) }
                    ?? file.devices[0].browser.map { ItemRef(.browser, $0.id) }.first { !accepted.contains($0) })
                for (pieces, outcome) in [(right.map(Optional.some), ConfrontationOutcome.full),
                                          ([right[0], nil, nil], .partial), ([wrong, wrong], .silent)] {
                    let game = Investigation(caseFile: file, rules: rules, clock: ManualClock())
                    game.start()
                    for case let piece? in pieces where !game.isPinned(piece) { game.togglePin(piece) }
                    #expect(game.confront(script.suspect))
                    for piece in pieces { #expect(game.answerStatement(with: piece), "\(file.id) \(script.suspect)") }
                    #expect(game.confrontationOutcome == outcome, "\(file.id) \(script.suspect)")
                    let verdict = try #require(game.maintainAccusation())
                    #expect(verdict.isCorrect == (script.suspect == file.solution.culprit))
                }
            }
        }
    }

    /// The game never says that someone lies, and no reply before the verdict says who did it.
    @Test func nobodyIsCalledALiar() throws {
        let words = try NSRegularExpression(pattern: #"(?i)\b(il|elle|vous) (ment|mentez|a menti|avez menti)\b|coupable|c'est moi qui l'ai fait|je l'ai poussé|je l'ai tué"#)
        for file in try games() {
            for script in file.confrontations ?? [] {
                for reply in script.replies {
                    for text in [reply.gesture, reply.text] {
                        #expect(words.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) == nil, "\(file.id): \(text)")
                    }
                }
            }
        }
    }
}
