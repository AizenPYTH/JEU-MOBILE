import Foundation
import Testing
import CaseEngine
import CaseLibrary

@Suite("Missing persons") struct SearchTests {
    private let catalog = try! CaseLibrary.loadSearch()

    @Test func theSmallCardsShowAFirstName() throws {
        for english in [false, true] {
            let names = try CaseLibrary.loadSearch(english: english).levels.map(\.shortName)
            #expect(names.contains("Agnès") && names.contains("Paul") && names.contains("Irène") && names.contains("Yann"))
            #expect(names.contains(english ? "Lila and Jules" : "Lila et Jules"))
            #expect(names.allSatisfy { $0.count > 2 && $0.count < 16 })
        }
    }

    @Test func everyLevelHasOneAnswerWithinTheTracesAllowed() throws {
        #expect(SearchValidator.validate(catalog) == [])
        #expect(catalog.levels.count == 24 && catalog.sectors == [1, 2, 3, 4])
        #expect(catalog.sectors.allSatisfy { catalog.sector($0).count == 6 })
    }

    /// Same levels, same logic, other words.
    @Test func englishIsTheSameGame() throws {
        let english = try CaseLibrary.loadSearch(english: true)
        #expect(SearchValidator.validate(english) == [])
        for (fr, en) in zip(catalog.levels, english.levels) {
            #expect(fr.id == en.id && fr.answer == en.answer && fr.budget == en.budget)
            #expect(fr.traces.map(\.rulesOut) == en.traces.map(\.rulesOut) && fr.traces.map(\.id) == en.traces.map(\.id))
            #expect(fr.story != en.story && fr.ending != en.ending && fr.lastSeen != en.lastSeen)
            for (a, b) in zip(fr.traces, en.traces) { #expect(a.text != b.text && a.why != b.why, "\(fr.id) \(a.id)") }
        }
    }

    /// Someone may be wrong from the third sector only, and every level of it has such a person.
    @Test func peopleAreWrongLate() {
        for level in catalog.levels {
            #expect(level.traces.contains { $0.mistaken == true } == (level.sector >= 3), "\(level.id)")
        }
    }

    @Test func harderAndHarder() {
        let places = catalog.sectors.map { catalog.sector($0).map(\.places.count).max() ?? 0 }
        #expect(places == [5, 6, 7, 8])
    }

    @Test func starsAndTeams() throws {
        let level = try #require(catalog.levels.first)
        var play = SearchPlay(levelID: level.id)
        #expect(play.stars(in: level, alreadyExplained: false) == 0)
        let sent = play.send(to: level.answer, in: level)
        #expect(sent && play.isOver && play.stars(in: level, alreadyExplained: false) == 3)
        #expect(play.stars(in: level, alreadyExplained: true) == 1)

        var slow = SearchPlay(levelID: level.id)
        for trace in level.traces { slow.ask(trace.id, in: level) }
        #expect(slow.asked.count == level.budget)
        let other = try #require(level.places.first { $0.id != level.answer })
        slow.send(to: other.id, in: level)
        #expect(!slow.isOver && slow.struck.contains(other.id) && slow.teamsLeft == 1)
        let again = slow.send(to: other.id, in: level)
        #expect(!again)
        slow.send(to: level.answer, in: level)
        #expect(slow.found && slow.stars(in: level, alreadyExplained: false) == 1)
    }

    /// Whatever the results, playing every level opens the next sector.
    @Test func nobodyIsEverStuck() {
        var progress = SearchProgress()
        var steps = 0
        while let level = progress.next(in: catalog), steps < 200 {
            steps += 1
            #expect(progress.isOpen(level, in: catalog))
            var play = SearchPlay(levelID: level.id)
            if !progress.isDone(level.id) {
                // The worst player: both teams wrong the first time.
                for place in level.places.filter({ $0.id != level.answer }).prefix(2) { play.send(to: place.id, in: level) }
            } else {
                play.send(to: level.answer, in: level)
            }
            progress.record(play, level: level, date: .now)
            if catalog.levels.allSatisfy({ (progress.stars[$0.id] ?? 0) >= 1 }) { break }
        }
        #expect(catalog.levels.allSatisfy { progress.stars[$0.id] == 1 })
        #expect(progress.log.count == 48)
    }

    @Test func theSaveSurvivesMissingFields() throws {
        let old = try JSONDecoder().decode(SearchProgress.self, from: Data(#"{"stars":{"s101":2}}"#.utf8))
        #expect(old.stars == ["s101": 2] && old.log.isEmpty && old.current == nil && old.expressBest == 0)
        let same = try JSONDecoder().decode(SearchProgress.self, from: JSONEncoder().encode(old))
        #expect(same == old)
    }

    /// Two thousand rounds: always one place left, always the answer, never found with a single trace.
    @Test func expressRoundsAreFair() {
        for seed in 0..<100 {
            for number in 1...20 {
                let round = ExpressGenerator.round(number, seed: UInt64(seed))
                #expect(round.remaining.map(\.id) == [round.answer])
                #expect((2...4).contains(round.traces.count))
                #expect(Set(round.places.map(\.template)).count == round.places.count)
                for trace in round.traces {
                    #expect(round.places.filter { !round.isExcluded($0, by: trace) }.count > 1)
                }
                #expect(round == ExpressGenerator.round(number, seed: UInt64(seed)))
            }
        }
        #expect(ExpressGenerator.round(1, seed: 1).places.count == 4 && ExpressGenerator.round(20, seed: 1).places.count == 8)
        #expect(ExpressGenerator.round(1, seed: 1) != ExpressGenerator.round(1, seed: 2))
    }
}
