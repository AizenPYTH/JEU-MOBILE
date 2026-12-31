import Foundation

/// « L'affaire du jour »: a one-minute challenge, the same for everyone on a given local date. Offline,
/// no account, no server. The 120 challenges are data (`Resources/Daily/daily.json`, written by
/// scripts/daily/gen_daily.py); after the last one, back to the first.
public struct DailyChallenge: Codable, Sendable, Identifiable, Hashable {
    public enum Format: String, Codable, Sendable, CaseIterable {
        /// LE MENSONGE: a statement, five pieces, one of them contradicts it.
        case lie
        /// LA CHRONOLOGIE: five pieces to put in order.
        case order
        /// LE CODE: three clues, four digits.
        case code
    }

    public var id: String
    public var format: Format
    /// 1 (easy) to 3 (hard).
    public var level: Int
    public var title: String
    /// Whose statement it is (`lie`).
    public var who: String?
    /// The statement (`lie`), or one line of context.
    public var context: String
    public var pieces: [DailyPiece]
    /// `lie`: the piece; `order`: the five pieces, first to last; `code`: the four digits.
    public var answer: [String]
    /// Shown once it is over (`lie`, `code`).
    public var explanation: String?
    /// `order`: why each piece comes after the one before (four reasons).
    public var steps: [String]?
}

public struct DailyPiece: Codable, Sendable, Identifiable, Hashable {
    public enum Kind: String, Codable, Sendable {
        case message, photo, ticket, call, note, mail, agenda, log, control
    }

    public var id: String
    public var kind: Kind
    public var source: String
    public var text: String
}

/// A day of the calendar where the player is, without a time or a zone.
public struct DayStamp: Codable, Sendable, Hashable, Comparable, CustomStringConvertible {
    /// Days since Monday 4 January 2027 (negative before).
    public var index: Int

    public init(index: Int) { self.index = index }

    /// The local date of an instant.
    public init(_ date: Date, calendar: Calendar) {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let day = gregorian.dateComponents([.year, .month, .day], from: date)
        // Counted at noon UTC: a change of clocks never adds or removes a day.
        gregorian.timeZone = TimeZone(secondsFromGMT: 0)!
        func noon(_ c: DateComponents) -> Date {
            gregorian.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12))!
        }
        let start = noon(DateComponents(year: 2027, month: 1, day: 4))
        index = Int((noon(day).timeIntervalSince(start) / 86_400).rounded())
    }

    /// 0 = Monday … 6 = Sunday.
    public var weekday: Int { Self.mod(index, 7) }
    public var previous: DayStamp { DayStamp(index: index - 1) }
    public var description: String { "\(index)" }
    public static func < (a: DayStamp, b: DayStamp) -> Bool { a.index < b.index }

    static func mod(_ a: Int, _ n: Int) -> Int { ((a % n) + n) % n }
}

public struct DailyCatalog: Codable, Sendable {
    public var schema: Int
    public var challenges: [DailyChallenge]

    /// The first series (60 challenges, versions 1.1 to 1.4) was dealt from the first day; the second one
    /// starts on Monday 11 January 2027. Before that day nothing moves: what was played stays what it was.
    static let firstSeries = 60
    static let secondSeriesStart = 7

    private func place(_ index: Int) -> Int {
        guard challenges.count > Self.firstSeries else { return DayStamp.mod(index, challenges.count) }
        guard index >= Self.secondSeriesStart else { return DayStamp.mod(index, Self.firstSeries) }
        return DayStamp.mod(Self.firstSeries + index - Self.secondSeriesStart, challenges.count)
    }

    /// The challenge of a day. The list is dealt seven by seven to the weeks; inside a week, the
    /// hardest come last (Saturday, Sunday).
    public func challenge(on day: DayStamp) -> DailyChallenge {
        let monday = day.index - day.weekday
        let week = (0..<7).map { place(monday + $0) }
        let sorted = week.enumerated().sorted {
            (challenges[$0.element].level, $0.offset) < (challenges[$1.element].level, $1.offset)
        }
        return challenges[sorted[day.weekday].element]
    }

    /// « N° 12 »: 1 to 120, then 1 again.
    public func number(on day: DayStamp) -> Int { place(day.index) + 1 }
}

/// The player's attempt at one day's challenge: two tries, then the explanation.
public struct DailyPlay: Codable, Sendable, Hashable {
    public static let tries = 2

    public var day: DayStamp
    /// What was answered, in order (same form as `DailyChallenge.answer`).
    public var answers: [[String]] = []
    public var solved = false

    public init(day: DayStamp) { self.day = day }

    public var isOver: Bool { solved || answers.count >= Self.tries }
    public var triesLeft: Int { isOver ? 0 : Self.tries - answers.count }

    /// Records an answer; false when it is over or incomplete, or the same wrong answer again (free).
    @discardableResult
    public mutating func answer(_ answer: [String], to challenge: DailyChallenge) -> Bool {
        guard !isOver, answer.count == challenge.answer.count, !answers.contains(answer) else { return false }
        answers.append(answer)
        solved = answer == challenge.answer
        return true
    }

    /// After a wrong order or code: how many are in their place.
    public func wellPlaced(in challenge: DailyChallenge) -> Int? {
        guard challenge.format != .lie, let last = answers.last, !solved else { return nil }
        return zip(last, challenge.answer).filter { $0 == $1 }.count
    }
}

public enum DailyStreak {
    /// Days in a row with a finished challenge, up to today (or yesterday, today not played yet).
    /// Solved or not: playing is what counts.
    public static func count(_ played: Set<DayStamp>, today: DayStamp) -> Int {
        var day = played.contains(today) ? today : today.previous
        var count = 0
        while played.contains(day) { count += 1; day = day.previous }
        return count
    }
}

public enum DailyCatchUp {
    /// With today, a whole week.
    public static let daysBack = 6

    /// The days just before today whose challenge is not finished, the most recent first.
    public static func days(finished: Set<DayStamp>, today: DayStamp) -> [DayStamp] {
        (1...daysBack).map { DayStamp(index: today.index - $0) }.filter { !finished.contains($0) }
    }
}

public enum DailyValidator {
    public static func validate(_ catalog: DailyCatalog) -> [String] {
        var issues: [String] = []
        if Set(catalog.challenges.map(\.id)).count != catalog.challenges.count { issues.append("two challenges share an id") }
        for c in catalog.challenges {
            func fail(_ text: String) { issues.append("\(c.id): \(text)") }
            let ids = c.pieces.map(\.id)
            if Set(ids).count != ids.count { fail("two pieces share an id") }
            if !(1...3).contains(c.level) { fail("level \(c.level)") }
            if c.title.isEmpty || c.context.isEmpty || c.pieces.contains(where: { $0.text.isEmpty || $0.source.isEmpty }) { fail("empty text") }
            for piece in c.pieces where piece.text.count > 170 { fail("piece \(piece.id) is too long") }
            switch c.format {
            case .lie:
                if ids.count != 5 || c.answer.count != 1 || !ids.contains(c.answer.first ?? "") { fail("a lie needs 5 pieces and one answer") }
                if (c.who ?? "").isEmpty || (c.explanation ?? "").isEmpty { fail("who, or explanation, missing") }
            case .order:
                if ids.count != 5 || Set(c.answer) != Set(ids) || c.answer.count != 5 { fail("an order needs its 5 pieces") }
                if c.steps?.count != 4 { fail("an order needs 4 reasons: without them it may have two answers") }
                if ids == c.answer { fail("already in order") }
            case .code:
                if ids.count != 3 || c.answer.count != 4 || !c.answer.allSatisfy({ $0.count == 1 && $0.first!.isNumber }) { fail("a code needs 3 clues and 4 digits") }
                if (c.explanation ?? "").isEmpty { fail("explanation missing") }
                let code = c.answer.joined()
                if c.pieces.contains(where: { $0.text.contains(code) }) { fail("a clue gives the code away") }
            }
        }
        return issues
    }
}
