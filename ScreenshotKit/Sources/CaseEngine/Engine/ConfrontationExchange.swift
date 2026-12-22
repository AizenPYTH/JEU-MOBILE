/// The rules of the confrontation (the data is in `Confrontation`). Free, off the clock, and without
/// any effect on the mark.
extension Investigation {
    /// The confrontation of the suspect being faced.
    public var confrontationScript: Confrontation? {
        confrontation.flatMap { state in caseFile.confrontation(of: state.suspect) }
    }

    /// The statement waiting for an answer (nil: the exchange is over).
    public var openStatement: ConfrontationStatement? {
        guard let state = confrontation, let script = confrontationScript, !hasAskedForLawyer,
              state.answers.count < script.statements.count else { return nil }
        return script.statements[state.answers.count]
    }

    public var isConfrontationOver: Bool { confrontation != nil && openStatement == nil }

    /// Whether an answer touched its statement (nil: let go).
    public func isRight(_ answer: ConfrontationAnswer) -> Bool? {
        guard let piece = answer.piece, let script = confrontationScript,
              let statement = script.statements.first(where: { $0.id == answer.statement }) else { return nil }
        return statement.pieces.contains { Self.covers(piece, $0) }
    }

    public var hasAskedForLawyer: Bool {
        (confrontation?.answers ?? []).filter { isRight($0) == false }.count > Confrontation.mistakesAllowed
    }

    public var confrontationOutcome: ConfrontationOutcome? {
        guard let state = confrontation, let script = confrontationScript, isConfrontationOver else { return nil }
        let right = state.answers.filter { isRight($0) == true }.count
        if hasAskedForLawyer || right == 0 { return .silent }
        return right == script.statements.count ? .full : .partial
    }

    /// « Revenir au dossier »: once in an investigation, while time remains.
    public var canReturnToFile: Bool { isConfrontationOver && !hasReturnedToFile && remainingSeconds > 0 }

    /// A photo filed from the library counts for its analysis, and the other way round.
    static func covers(_ piece: ItemRef, _ wanted: ItemRef) -> Bool {
        if piece == wanted { return true }
        let photo: Set<ItemRef.Kind> = [.photo, .photoInfo]
        return photo.contains(piece.kind) && photo.contains(wanted.kind) && piece.id == wanted.id
    }
}

extension CaseFile {
    public func confrontation(of suspect: SuspectID) -> Confrontation? {
        confrontations?.first { $0.suspect == suspect }
    }
}
