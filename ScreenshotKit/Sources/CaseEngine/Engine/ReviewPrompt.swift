import Foundation

/// When Apple's own review window may be asked for: right after something went well, back on the Bureau,
/// never during a case nor after a failure, and rarely (Apple shows it three times a year at most anyway).
public enum ReviewPrompt {
    /// What just went well.
    public struct Moment: Sendable {
        /// Different investigations solved, the last one included.
        public var solvedCases = 0
        /// The mark of the investigation just solved (nil: something else was finished).
        public var mark: Int?
        /// The case was solved by its first conclusion.
        public var justSolved = false
        public var newRank = false
        public var newDistinction = false
        /// Days in a row of « L'affaire du jour », when it was just solved.
        public var streak = 0

        public init() {}
    }

    public static let daysBetween = 60
    public static let excellentMark = 80
    static let streaks: Set<Int> = [5, 10, 30]

    public static func isDue(_ moment: Moment, lastAsked: Date?, now: Date) -> Bool {
        if let lastAsked, now.timeIntervalSince(lastAsked) < Double(daysBetween) * 86_400 { return false }
        if streaks.contains(moment.streak) { return true }
        guard moment.justSolved else { return false }
        if (moment.mark ?? 0) >= excellentMark { return true }
        // The first case solved is always one of these moments: a rank and a distinction come with it.
        return moment.newRank || moment.newDistinction || moment.solvedCases % 3 == 0 || lastAsked == nil
    }
}
