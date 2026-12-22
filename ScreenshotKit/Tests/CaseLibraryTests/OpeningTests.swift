import Foundation
import Testing
import CaseEngine
@testable import CaseLibrary

/// The opening of each case (black screen → one notification): always there, never a clue.
@Suite("Opening")
struct OpeningTests {
    @Test func everyCaseHasAnOpening() throws {
        for file in try CaseLibrary.loadCases() {
            let notice = try #require(file.openingNotification, "\(file.id) has no opening")
            #expect(!notice.sender.isEmpty && !notice.text.isEmpty)
            #expect(notice.text.count <= OpeningNotice.maximumLength)
        }
    }

    /// Two cases never open on the same message.
    @Test func openingsAreDifferent() throws {
        let texts = try CaseLibrary.loadCases().compactMap { $0.openingNotification?.text }
        #expect(Set(texts).count == texts.count)
    }

    @Test func theValidatorRefusesAnOpeningThatGivesAClue() throws {
        let file = try #require(try CaseLibrary.loadCases().first { $0.id == "case_001" })
        func issues(_ change: (inout CaseFile) -> Void) -> [String] {
            var copy = file
            change(&copy)
            return CaseValidator.validate(copy).map(\.message)
        }
        #expect(issues { _ in }.isEmpty)
        #expect(issues { $0.opening = OpeningNotice(message: "nope") }.contains { $0.contains("unknown message") })
        // Emma is the culprit; her photo message is evidence.
        let culprit = issues { $0.opening = OpeningNotice(message: "m_emma_2230") }
        #expect(culprit.contains { $0.contains("comes from the culprit") })
        #expect(culprit.contains { $0.contains("gives evidence away") })
        #expect(issues { $0.opening = OpeningNotice(message: "m_c_lucas_025", excerpt: "Autre texte") }.contains { $0.contains("beginning") })
        // Naming the culprit is refused, whoever writes.
        let named = issues { copy in
            for c in copy.devices[0].conversations.indices {
                for m in copy.devices[0].conversations[c].messages.indices where copy.devices[0].conversations[c].messages[m].id == "m_c_lucas_025" {
                    copy.devices[0].conversations[c].messages[m].text = "Demande à Emma"
                }
            }
        }
        #expect(named.contains { $0.contains("names the culprit") })
    }
}

/// Nothing in the game promises content that is not there (decision for 1.0).
@Suite("No promise")
struct NoPromiseTests {
    @Test func noTextAnnouncesContentToCome() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let catalog = try String(contentsOf: root.appendingPathComponent("Sources/ScreenshotUI/Resources/Localizable.xcstrings"), encoding: .utf8).lowercased()
        for words in ["bientôt", "coming soon", "à suivre", "to be continued", "prochaine version"] {
            #expect(!catalog.contains(words), "« \(words) » in the interface")
        }
    }
}
