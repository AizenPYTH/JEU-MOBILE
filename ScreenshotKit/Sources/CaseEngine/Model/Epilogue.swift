import Foundation

/// « Et après ? »: on the report, three or four messages or press cuttings from the days that follow,
/// and a few words from Commander Lacaze. They depend on how the investigation ended.
///
/// When it is not solved, nothing here says who did it (the validator refuses the culprit's name).
public struct Epilogue: Codable, Sendable, Hashable {
    /// Length of Lacaze's last words, in seconds.
    public static let longestVoice = 11
    public static let longestText = 200

    public struct Item: Codable, Sendable, Hashable {
        public enum Kind: String, Codable, Sendable { case message, press }
        public var kind: Kind
        /// Who writes, or the name of the newspaper.
        public var from: String
        /// Press only.
        public var title: String? = nil
        public var text: String
    }

    public enum Ending: String, Codable, Sendable, CaseIterable {
        case solved, solvedSilent, wrong, timeout
    }

    public var solved: [Item]
    /// Solved, but the culprit asked for a lawyer.
    public var solvedSilent: [Item]
    public var wrong: [Item]
    /// Not solved, and the time was up.
    public var timeout: [Item]
    public var lacazeSolved: CaseBriefing
    public var lacazeFailed: CaseBriefing

    public subscript(_ ending: Ending) -> [Item] {
        switch ending {
        case .solved: solved
        case .solvedSilent: solvedSilent
        case .wrong: wrong
        case .timeout: timeout
        }
    }

    public func lacaze(_ ending: Ending) -> CaseBriefing {
        ending == .solved || ending == .solvedSilent ? lacazeSolved : lacazeFailed
    }
}

extension Verdict {
    public var ending: Epilogue.Ending {
        if isCorrect { return confrontation == .silent ? .solvedSilent : .solved }
        return remainingSeconds <= 0 ? .timeout : .wrong
    }
}

extension CaseValidator {
    static func validateEpilogue(_ file: CaseFile, fail: (String) -> Void) {
        guard let epilogue = file.epilogue else { return }
        let culprit = file.suspects.first { $0.id == file.solution.culprit }
        let name = culprit.flatMap { s in file.devices.lazy.compactMap { $0.contacts.first { $0.id == s.contact } }.first }?.name ?? ""
        let parts = Set(name.lowercased().split { !$0.isLetter }.filter { $0.count > 2 }.map(String.init))
        func names(_ text: String) -> Bool {
            !parts.isDisjoint(with: text.lowercased().split { !$0.isLetter }.map(String.init))
        }
        for ending in Epilogue.Ending.allCases {
            let items = epilogue[ending]
            let solved = ending == .solved || ending == .solvedSilent
            if !(3...4).contains(items.count) { fail("epilogue \(ending.rawValue): \(items.count) items") }
            for item in items {
                if item.from.isEmpty || item.text.isEmpty || item.text.count > Epilogue.longestText {
                    fail("epilogue \(ending.rawValue): « \(item.text.prefix(30)) » is empty or too long")
                }
                if (item.kind == .press) != (item.title != nil) { fail("epilogue \(ending.rawValue): only a press cutting has a title") }
                if !solved, names([item.from, item.title ?? "", item.text].joined(separator: " ")) {
                    fail("epilogue \(ending.rawValue): it names the culprit")
                }
            }
        }
        for voice in [epilogue.lacazeSolved, epilogue.lacazeFailed] {
            let words = voice.text.split(whereSeparator: \.isWhitespace).count
            if !(1...Epilogue.longestVoice).contains(voice.seconds) || words > voice.seconds * 4 {
                fail("epilogue: Lacaze speaks \(voice.seconds) s for \(words) words")
            }
        }
        if names(epilogue.lacazeFailed.text) { fail("epilogue: Lacaze names the culprit") }
    }
}
