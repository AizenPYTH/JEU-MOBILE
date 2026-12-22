/// A voice message: `Message.text` is its transcript. Listening to it (or reading the transcript)
/// costs time once; until then the phone only shows that there is one and how long it lasts.
/// The game is always playable without sound: without a recording, only the transcript is offered.
public struct VoiceNote: Codable, Sendable, Hashable {
    /// Length shown on the bubble.
    public var seconds: Int
    /// Name of the recording (without extension), when there is one.
    public var audio: String? = nil
    /// How it must be read (for the recording list, never shown).
    public var tone: String? = nil
}

/// Someone close to the victim who writes to the player, in a thread apart from the seized phone.
/// They ask short questions that say where to look; the player answers with a piece of the Carnet.
/// Answering is optional and never counts in the score. They never say who is responsible
/// (the validator refuses the culprit's name in anything they write).
public struct Relative: Codable, Sendable, Hashable {
    public static let questionCount = 4...6
    public static let longestText = 200

    public var name: String
    /// « Sœur de Clémence ».
    public var relation: String
    /// Their entry in the phone, when they have one.
    public var contact: ContactID? = nil
    /// Investigation time after which the first message arrives.
    public var afterSeconds: Int
    /// First message.
    public var intro: String
    public var questions: [RelativeQuestion]
    /// Last message, once every question is answered or left.
    public var closing: String
    /// The item of the phone that proves one of their statements false (a relative who lies).
    public var lie: RelativeLie? = nil
}

/// Design data of a lying relative: what they said, and what in the phone proves it false.
public struct RelativeLie: Codable, Sendable, Hashable {
    /// The question that lets the player show the proof.
    public var question: String
    public var proof: [ItemRef]
}

public struct RelativeQuestion: Codable, Sendable, Identifiable, Hashable {
    public var id: String
    public var text: String
    /// Pieces that answer it.
    public var accepts: [ItemRef]
    /// What they write when one of these is shown.
    public var reaction: String
    /// What they write for any other piece (the question stays open).
    public var otherwise: String
}

/// One thing the player sent: a piece, or nothing (« Je ne sais pas encore »).
public struct RelativeAnswer: Codable, Sendable, Hashable {
    public var question: String
    public var piece: ItemRef?

    public init(question: String, piece: ItemRef?) {
        self.question = question
        self.piece = piece
    }
}

/// A line of the thread, as displayed.
public struct RelativeLine: Sendable, Hashable, Identifiable {
    public enum Content: Sendable, Hashable {
        /// Written by the relative.
        case text(String)
        /// Sent by the player.
        case piece(ItemRef)
        /// The player left the question.
        case skipped
    }

    public var id: Int
    public var content: Content
    public var isFromPlayer: Bool {
        if case .text = content { false } else { true }
    }
}
