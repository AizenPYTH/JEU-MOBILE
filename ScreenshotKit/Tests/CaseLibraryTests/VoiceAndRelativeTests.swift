import Foundation
import Testing
import CaseEngine
@testable import CaseLibrary

@Suite("Relatives and voice messages of the shipped cases")
struct VoiceAndRelativeTests {
    private struct Script: Decodable {
        struct Voice: Decodable { var id, message, text: String; var `case`: String }
        var voices: [Voice]
    }

    private static let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func voices(_ file: CaseFile) -> [Message] {
        file.devices.flatMap(\.conversations).flatMap(\.messages).filter { $0.voice != nil }
    }

    @Test func everyInvestigationHasARelativeAndVoices() throws {
        for file in try CaseLibrary.loadCases() where !file.isAlibi {
            #expect(file.relative != nil, "\(file.id)")
            // Four at most: case #010 needs three real messages and the one made from them.
            #expect((1...4).contains(Self.voices(file).count), "\(file.id)")
        }
    }

    /// Every question can be answered in a real game: its piece exists and can be filed.
    @Test func everyQuestionCanBeAnswered() throws {
        let rules = try CaseLibrary.loadRules()
        for file in try CaseLibrary.loadCases() {
            guard let relative = file.relative else { continue }
            let clock = ManualClock()
            let game = Investigation(caseFile: file, rules: rules, clock: clock)
            game.start()
            while !game.hasRelativeWritten { clock.advance(by: 1); game.tick() }
            for question in relative.questions {
                #expect(game.openQuestion?.id == question.id, "\(file.id)")
                game.togglePin(question.accepts[0])
                #expect(game.answerRelative(with: question.accepts[0]), "\(file.id) \(question.id)")
            }
            #expect(game.openQuestion == nil)
        }
    }

    /// Lacaze's messages are short (10 s for the first launch), and the validator keeps suspects out of them.
    @Test func briefingsAreShortAndNameNoSuspect() throws {
        for file in try CaseLibrary.loadCases() {
            if file.isMainInvestigation { #expect(file.briefing != nil, "\(file.id)") }
            guard let briefing = file.briefing else { continue }
            #expect(briefing.seconds <= (file.id == "case_001" ? CaseBriefing.longestAtFirstLaunch : CaseBriefing.longest), "\(file.id)")
            var named = file
            let suspect = file.devices[0].contacts.first { $0.id == file.suspects[0].contact }
            named.briefing?.text += " " + (suspect?.name ?? "")
            #expect(CaseValidator.validate(named).contains { "\($0)".contains("briefing") }, "\(file.id)")
        }
    }

    /// Every investigation says what came next, for each of the four endings, and a failure never
    /// names the culprit.
    @Test func everyInvestigationHasItsEpilogue() throws {
        for file in try CaseLibrary.loadCases() where file.isMainInvestigation {
            let epilogue = try #require(file.epilogue, "\(file.id)")
            #expect(Set(Epilogue.Ending.allCases.map { epilogue[$0] }).count == 4, "\(file.id)")
            #expect(epilogue.lacazeSolved.text != epilogue.lacazeFailed.text)
            var spoiled = file
            let culprit = file.suspects.first { $0.id == file.solution.culprit }?.contact
            let name = file.devices[0].contacts.first { $0.id == culprit }?.name ?? ""
            spoiled.epilogue?.wrong[0].text += " " + name
            #expect(CaseValidator.validate(spoiled).contains { "\($0)".contains("names the culprit") }, "\(file.id)")
        }
    }

    /// The words the player reads are the words recorded, without any acting tag.
    @Test(arguments: [false, true]) func transcriptsMatchTheRecordingScript(english: Bool) throws {
        let url = Self.root.deletingLastPathComponent().appendingPathComponent("scripts/audio/voices\(english ? "_en" : "").json")
        let script = try JSONDecoder().decode(Script.self, from: Data(contentsOf: url))
        var written: [String: (id: String, text: String)] = [:]
        for file in try CaseLibrary.loadCases(english: english) {
            for message in Self.voices(file) {
                let text = message.text ?? ""
                #expect(!text.contains("[") && !text.contains("]"), "\(message.id)")
                written[file.id + "/" + message.id] = (message.voice?.audio ?? "", text)
            }
            if let briefing = file.briefing { written[file.id + "/briefing"] = (briefing.audio ?? "", briefing.text) }
            if let epilogue = file.epilogue {
                written[file.id + "/epilogue.solved"] = (epilogue.lacazeSolved.audio ?? "", epilogue.lacazeSolved.text)
                written[file.id + "/epilogue.failed"] = (epilogue.lacazeFailed.audio ?? "", epilogue.lacazeFailed.text)
            }
        }
        #expect(written.count == script.voices.count)
        for voice in script.voices {
            let spoken = voice.text.replacingOccurrences(of: "\\[[^\\]]*\\]", with: "", options: .regularExpression)
                .split(whereSeparator: \.isWhitespace).joined(separator: " ")
            let shown = written[voice.case + "/" + voice.message]
            #expect(shown?.text == spoken, "\(voice.id)")
            #expect(shown?.id == voice.id, "\(voice.id)")
        }
    }

    /// #010: every sentence of the made-up message was really said, in one of the three others.
    @Test(arguments: [false, true]) func theFakeMessageIsMadeOfRealOnes(english: Bool) throws {
        let file = try #require(try CaseLibrary.loadCases(english: english).first { $0.id == "case_010" })
        let voices = Self.voices(file)
        let fake = try #require(voices.first { $0.id == "m10_faux" }?.text)
        let real = voices.filter { $0.id != "m10_faux" }.compactMap { $0.text?.lowercased() }
        #expect(real.count == 3)
        for sentence in fake.split(separator: ".") {
            let words = sentence.trimmingCharacters(in: .whitespaces).lowercased()
            #expect(real.contains { $0.contains(words) }, "« \(words) »")
        }
    }

    /// A recording in the app always belongs to a voice message.
    @Test func recordingsAreAllUsed() throws {
        let folder = Self.root.appendingPathComponent("Sources/ScreenshotUI/Resources/Voices")
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasSuffix(".m4a") && !$0.hasPrefix("st_") } // st_: the story's scenes (ShippedStoryTests)
        let cases = try CaseLibrary.loadCases()
        let names = Set(cases.flatMap(Self.voices).compactMap(\.voice?.audio) + cases.compactMap(\.briefing?.audio)
            + cases.compactMap(\.epilogue).flatMap { [$0.lacazeSolved, $0.lacazeFailed] }.compactMap(\.audio))
        #expect(files.contains("vm_001_maman.m4a"))
        // Each one exists in French and in English.
        #expect(Set(files) == Set(names.flatMap { [$0 + ".m4a", $0 + "_en.m4a"] }))
    }
}
