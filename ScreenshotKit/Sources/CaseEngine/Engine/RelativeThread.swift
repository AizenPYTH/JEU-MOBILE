/// The thread with the victim's relative. Free: it costs no time and no points.
extension Investigation {
    public var relative: Relative? { caseFile.relative }

    /// Their first message has arrived.
    public var hasRelativeWritten: Bool {
        guard let relative else { return false }
        return phase != .briefing && elapsedSeconds >= Double(relative.afterSeconds)
    }

    /// The question waiting for an answer (nil: not yet written, or all answered).
    public var openQuestion: RelativeQuestion? {
        guard hasRelativeWritten, let relative else { return nil }
        return relative.questions.first { !isSettled($0) }
    }

    /// Answered with a piece that fits, or left by the player.
    private func isSettled(_ question: RelativeQuestion) -> Bool {
        relativeAnswers.contains { answer in
            answer.question == question.id && (answer.piece.map(question.accepts.contains) ?? true)
        }
    }

    /// Everything written so far, oldest first.
    public var relativeThread: [RelativeLine] {
        guard hasRelativeWritten, let relative else { return [] }
        var lines: [RelativeLine.Content] = [.text(relative.intro)]
        for question in relative.questions {
            lines.append(.text(question.text))
            for answer in relativeAnswers where answer.question == question.id {
                if let piece = answer.piece {
                    lines.append(.piece(piece))
                    lines.append(.text(question.accepts.contains(piece) ? question.reaction : question.otherwise))
                } else {
                    lines.append(.skipped)
                }
            }
            if !isSettled(question) { return numbered(lines) }
        }
        lines.append(.text(relative.closing))
        return numbered(lines)
    }

    private func numbered(_ lines: [RelativeLine.Content]) -> [RelativeLine] {
        lines.enumerated().map { RelativeLine(id: $0.offset, content: $0.element) }
    }

    /// Lines the player has not seen yet.
    public var unreadRelativeLines: Int { max(0, relativeThread.count - relativeLinesRead) }

    /// Answers the open question with a filed piece. Returns false if there is no open question, the
    /// piece is not in the Carnet, or it was already shown for this question.
    @discardableResult
    public func answerRelative(with piece: ItemRef) -> Bool {
        guard phase == .investigating, let question = openQuestion, isPinned(piece) else { return false }
        let answer = RelativeAnswer(question: question.id, piece: piece)
        guard !relativeAnswers.contains(answer) else { return false }
        record(answer)
        return true
    }

    /// « Je ne sais pas encore »: leaves the open question and goes on to the next one.
    @discardableResult
    public func skipRelativeQuestion() -> Bool {
        guard phase == .investigating, let question = openQuestion else { return false }
        record(RelativeAnswer(question: question.id, piece: nil))
        return true
    }
}

/// Voice messages.
extension Investigation {
    /// The voice message was listened to, or its transcript read. (A message without voice: true.)
    public func isHeard(_ message: Message) -> Bool {
        message.voice == nil || seen.contains(ItemRef(.message, message.id))
    }

    /// The words of a message as far as the player knows them: nil for a voice message not heard yet.
    public func knownText(of message: Message) -> String? {
        isHeard(message) ? message.text : nil
    }
}
