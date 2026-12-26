import Foundation
import Testing
@testable import CaseEngine
@testable import CaseLibrary

/// The English files are made from the French ones (`scripts/translate.py build`): same game, other words.
@Suite("English content")
struct EnglishTests {
    private static let french = try! CaseLibrary.loadCases()
    private static let english = try! CaseLibrary.loadCases(english: true)

    @Test func everyCaseIsValidInEnglish() {
        #expect(Self.english.map(\.id) == Self.french.map(\.id))
        for file in Self.english { #expect(CaseValidator.validate(file).map(\.message) == [], "\(file.id)") }
    }

    /// Same pieces, same culprit, same locks: only the words change.
    @Test func theSolutionIsTheSame() {
        for (fr, en) in zip(Self.french, Self.english) {
            #expect(fr.solution.culprit == en.solution.culprit, "\(fr.id)")
            #expect(fr.evidence.map(\.id) == en.evidence.map(\.id), "\(fr.id)")
            #expect(fr.suspects.map(\.id) == en.suspects.map(\.id), "\(fr.id)")
            #expect(fr.devices.map { ($0.places ?? []).map(\.id) } == en.devices.map { ($0.places ?? []).map(\.id) }, "\(fr.id)")
            #expect(fr.minimalPath == en.minimalPath, "\(fr.id)")
        }
    }

    /// No French sentence is left: the little words that English never uses.
    @Test func noFrenchSentenceIsLeft() throws {
        let folder = CaseLibrary.casesDirectory(english: true)
        let words = try NSRegularExpression(pattern: #""(?:text|title|name|about|synopsis|body|verdict|meaning)" ?: "[^"]*\b(?:vous|c'est|n'est|qu'il|j'ai|était|avec|dans|mais|sans|pourquoi|parce|elle)\b[^"]*""#)
        for url in try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) {
            let text = try String(contentsOf: url, encoding: .utf8)
            let found = words.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { Range($0.range, in: text).map { String(text[$0]) } }
            #expect(found == [], "\(url.lastPathComponent)")
        }
    }

    @Test func theDailyChallengesAreTheSame() throws {
        let fr = try CaseLibrary.loadDaily(), en = try CaseLibrary.loadDaily(english: true)
        #expect(DailyValidator.validate(en) == DailyValidator.validate(fr))
        #expect(fr.challenges.map(\.id) == en.challenges.map(\.id))
        #expect(fr.challenges.map(\.answer) == en.challenges.map(\.answer))
        #expect(zip(fr.challenges, en.challenges).allSatisfy { $0.title != $1.title })
    }

    /// The player may search the way the messages are written.
    @Test func searchUnderstandsEnglishDates() {
        #expect(PhoneSearch.parseWeekday("saturday") == 6)
        #expect(MessageSearch.parseDate("sept 12") == MessageSearch.parseDate("12 sept"))
        #expect(MessageSearch.parseDate("09/13") == MessageSearch.parseDate("13/09"))
    }
}
