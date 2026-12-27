import Foundation
import Testing
@testable import CaseEngine

@Suite("Challenge levels")
struct ChallengeTests {
    @Test func levelsChangeOnlyTheDuration() {
        var file = Fixtures.caseFile
        file.challengeDurations = ["investigator": 900, "expert": 180]
        let rules = Fixtures.rules
        #expect(file.duration(for: .investigator, rules: rules) == 900)
        #expect(file.duration(for: .detective, rules: rules) == 300) // default factor 1
        #expect(file.duration(for: .expert, rules: rules) == 180)
        let expert = file.configured(for: .expert, rules: rules)
        #expect(expert.durationSeconds == 180)
        #expect(expert.evidence == file.evidence && expert.suspects == file.suspects) // same story
    }

    @Test func defaultFactorsRoundToHalfMinutes() {
        let file = Fixtures.caseFile // 300 s, no own durations
        #expect(file.duration(for: .investigator, rules: Fixtures.rules) == 570) // 300 × 1.875 = 562.5 → 570
        #expect(file.duration(for: .expert, rules: Fixtures.rules) == 180)       // 300 × 0.625 = 187.5 → 180
    }

    @Test func expertUnlocksOnceSolvedAtDetectiveOrHarder() {
        let rules = Fixtures.rules
        #expect(rules.isUnlocked(.investigator, solvedAt: []))
        #expect(rules.isUnlocked(.detective, solvedAt: []))
        #expect(!rules.isUnlocked(.expert, solvedAt: []))
        #expect(!rules.isUnlocked(.expert, solvedAt: [.investigator]))
        #expect(rules.isUnlocked(.expert, solvedAt: [.detective]))
        #expect(rules.isUnlocked(.expert, solvedAt: [.expert]))
    }

    @Test func thePlayRemembersItsLevelAcrossASaveAndTheTimerUsesItsDuration() throws {
        let rules = Fixtures.rules
        let file = Fixtures.caseFile.configured(for: .expert, rules: rules)
        let clock = ManualClock(start: Date(timeIntervalSince1970: 1_000_000))
        let game = Investigation(caseFile: file, rules: rules, clock: clock, challenge: .expert)
        game.start()
        for _ in 0..<10 { clock.advance(by: 1); game.tick() } // real time runs one tick at a time
        #expect(game.remainingSeconds == 170)
        let snapshot = try #require(game.snapshot())
        #expect(snapshot.challenge == .expert && snapshot.durationSeconds == 180)
        let restored = try #require(Investigation(restoring: snapshot, caseFile: Fixtures.caseFile, rules: rules, clock: clock))
        #expect(restored.challenge == .expert && restored.durationSeconds == 180 && restored.remainingSeconds == 170)
    }

    /// « Tranquille »: nothing is ever taken, nothing runs out, and a perfect mark stays possible.
    @Test func calmHasNoCountdown() throws {
        let rules = Fixtures.rules
        let clock = ManualClock(start: Date(timeIntervalSince1970: 1_000_000))
        let game = Investigation(caseFile: Fixtures.caseFile.configured(for: .calm, rules: rules), rules: rules, clock: clock, challenge: .calm)
        game.start()
        game.openApp(.messages)
        game.openConversation("c_lucas")
        #expect(game.penaltySeconds == 0 && game.remainingSeconds == 300)
        #expect(!game.drainEvents().contains { if case .timeSpent = $0 { true } else { false } })
        for _ in 0..<4000 { clock.advance(by: 1); game.tick() }
        #expect(game.phase == .investigating && game.remainingSeconds == 300 && !game.isLowOnTime)
        #expect(game.elapsedSeconds == 4000)
        #expect(game.deliveredEvents.count == 2) // the phone still lives
        // The phone's clock stops after half an hour: no change of day under the player's eyes.
        #expect(game.phoneNow == Fixtures.caseFile.phoneStartTime.adding(seconds: 1800))
        // No hint waits for the end of a countdown that does not exist.
        #expect(game.caseFile.hints.allSatisfy { _ in game.useHint() != nil })

        let saved = try #require(game.snapshot())
        let restored = try #require(Investigation(restoring: saved, caseFile: Fixtures.caseFile, rules: rules, clock: clock))
        #expect(!restored.isTimed && restored.elapsedSeconds == 4000 && restored.remainingSeconds == 300)

        let verdict = try #require(game.accuse("s_emma"))
        #expect(!verdict.isTimed && verdict.elapsedSeconds == 4000 && verdict.scoreParts.time == 0)
        // What the time left would have earned goes to what was found.
        let whole = rules.scoring.found + rules.scoring.timeLeft
        #expect(verdict.scoreParts.found == Int(Double(verdict.foundCount) / Double(verdict.totalCount) * Double(whole)))
        #expect(rules.scoring.correctSuspect + whole + rules.scoring.notebookPrecision == 100)
    }

    @Test func calmUnlocksNothingAndIsAlwaysOpen() {
        let rules = Fixtures.rules
        #expect(rules.isUnlocked(.calm, solvedAt: []))
        #expect(!rules.isUnlocked(.expert, solvedAt: [.calm]))
    }

    @Test func gamesSavedBeforeLevelsResumeAsDetective() throws {
        let (game, clock) = Fixtures.investigation()
        game.start()
        var snapshot = try #require(game.snapshot())
        snapshot.challenge = nil
        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(InvestigationSnapshot.self, from: data)
        let restored = try #require(Investigation(restoring: decoded, caseFile: Fixtures.caseFile, rules: Fixtures.rules, clock: clock))
        #expect(restored.challenge == .detective)
    }
}

@Suite("Places on the map")
struct PlacesTests {
    static func file(revealedBy: [ItemRef]?) -> CaseFile {
        var file = Fixtures.caseFile
        file.devices[0].places.append(Place(id: "pl2", name: "Rocade", kind: .road, x: 0.5, y: 0.5,
                                            latitude: 43.3, longitude: 5.4, revealedBy: revealedBy))
        file.devices[0].tracks[0].points.append(TrackPoint(id: "tp2", at: Fixtures.m("2026-09-12 20:00"), place: "pl2", note: nil))
        return file
    }

    @Test func aHiddenPlaceAppearsOnceItsClueIsSeen() {
        let game = Investigation(caseFile: Self.file(revealedBy: [ItemRef(.calendar, "cal1")]), rules: Fixtures.rules, clock: ManualClock())
        game.start()
        #expect(game.knownPlaces.map(\.id) == ["pl1"])
        game.openCalendarEvent("cal1")
        #expect(game.knownPlaces.map(\.id) == ["pl1", "pl2"])
    }

    @Test func aHiddenPlaceAppearsOnceARouteThroughItIsOpened() {
        let game = Investigation(caseFile: Self.file(revealedBy: [ItemRef(.calendar, "cal1")]), rules: Fixtures.rules, clock: ManualClock())
        game.start()
        game.openTrack("t_emma")
        #expect(game.knownPlaces.contains { $0.id == "pl2" })
    }

    @Test func coordinatesAndCluesAreValidated() {
        var file = Self.file(revealedBy: [ItemRef(.note, "nope")])
        file.devices[0].places[0].latitude = 43
        let issues = CaseValidator.validate(file).map(\.message)
        #expect(issues.contains { $0.contains("revealed by unknown") })
        #expect(issues.contains { $0.contains("both latitude and longitude") })
    }
}

@Suite("First lead")
struct FirstLeadTests {
    @Test func theFirstLeadNeverNamesTheCulprit() {
        var file = Fixtures.caseFile
        file.firstLead = "Ses derniers messages de samedi soir."
        #expect(CaseValidator.validate(file).isEmpty)
        file.firstLead = "Demandez-vous où était Emma à 22:00."
        #expect(CaseValidator.validate(file).contains { $0.message.contains("names the culprit") })
        file.firstLead = "  "
        #expect(CaseValidator.validate(file).contains { $0.message.contains("first lead is empty") })
    }
}
