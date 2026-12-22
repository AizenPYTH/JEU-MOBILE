/// The confrontation: once a suspect is designated and before the verdict, the player faces them. The
/// clock is stopped. They make three statements; to each one the player opposes a piece of their own
/// Carnet, or lets it go. Data only: the exchange itself is in `Investigation`.
///
/// Every suspect of a case has one, built the same way (the validator checks it): nothing in the
/// staging tells the culprit from the others. An innocent person tells the truth but keeps a small
/// secret of their own, and that is what the right pieces bring out.
public struct Confrontation: Codable, Sendable, Hashable {
    /// Same number of exchanges for everyone.
    public static let statementCount = 3
    /// At the second wrong piece the suspect asks for a lawyer.
    public static let mistakesAllowed = 1
    public static let longestText = 260

    public var suspect: SuspectID
    /// Their first words, sitting down.
    public var opening: ConfrontationReply
    public var statements: [ConfrontationStatement]
    /// After the second wrong piece.
    public var lawyer: ConfrontationReply
    /// Their last words before the player decides, without a word on who did it.
    public var closing: ConfrontationReply
    /// On the report, once the verdict is known: what they ended up saying.
    public var afterwards: Afterwards

    public struct Afterwards: Codable, Sendable, Hashable {
        public var full: String
        public var partial: String
        public var silent: String

        public subscript(_ outcome: ConfrontationOutcome) -> String {
            switch outcome {
            case .full: full
            case .partial: partial
            case .silent: silent
            }
        }
    }

    /// Every reply, in order (for the checks).
    public var replies: [ConfrontationReply] {
        [opening] + statements.flatMap { [$0.statement, $0.reaction, $0.otherwise, $0.unchallenged] } + [lawyer, closing]
    }
}

/// What a suspect does, then says. The gesture describes, it never interprets.
public struct ConfrontationReply: Codable, Sendable, Hashable {
    public var gesture: String
    public var text: String
}

public struct ConfrontationStatement: Codable, Sendable, Identifiable, Hashable {
    public var id: String
    public var statement: ConfrontationReply
    /// The pieces of the phone that touch it (any of them).
    public var pieces: [ItemRef]
    /// With one of these pieces: they hesitate, change their version, lose their temper.
    public var reaction: ConfrontationReply
    /// With any other piece: they recover.
    public var otherwise: ConfrontationReply
    /// The player lets it go.
    public var unchallenged: ConfrontationReply
}

/// What the player did with one statement (nil piece: let go).
public struct ConfrontationAnswer: Codable, Sendable, Hashable {
    public var statement: String
    public var piece: ItemRef?
}

/// How it ended: a stamp of its own on the result, without any effect on the mark.
public enum ConfrontationOutcome: String, Codable, Sendable, CaseIterable, Hashable {
    /// AVEUX COMPLETS: the three statements were answered with the right piece.
    case full
    /// AVEUX PARTIELS: one or two.
    case partial
    /// SILENCE: none, or a lawyer.
    case silent
}

/// The confrontation in progress.
public struct ConfrontationState: Codable, Sendable, Hashable {
    public var suspect: SuspectID
    public var answers: [ConfrontationAnswer] = []
}
