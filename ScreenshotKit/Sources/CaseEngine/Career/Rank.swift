import Foundation

/// Ranks of the BEN, by the number of investigations solved. The first four are those of the first
/// versions, at the same thresholds: an update never takes a rank away.
public enum Rank: Int, CaseIterable, Comparable, Sendable {
    case enqueteur, inspecteur, senior, experimente, capitaine, commandant, commissaire, divisionnaire

    public static func < (lhs: Rank, rhs: Rank) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Investigations to solve to hold this rank.
    public var threshold: Int {
        switch self {
        case .enqueteur: 0
        case .inspecteur: 1
        case .senior: 2
        case .experimente: 4
        case .capitaine: 7
        case .commandant: 11
        case .commissaire: 16
        case .divisionnaire: 22
        }
    }

    public static func forSolved(_ solved: Int) -> Rank {
        allCases.last { solved >= $0.threshold } ?? .enqueteur
    }

    public var next: Rank? { Rank(rawValue: rawValue + 1) }

    /// Investigations to solve to reach the next rank (nil at the top).
    public var nextThreshold: Int? { next?.threshold }

    /// 0…1 between this rank and the next one (1 at the top).
    public func progress(solved: Int) -> Double {
        guard let goal = nextThreshold else { return 1 }
        return min(1, max(0, Double(solved - threshold) / Double(goal - threshold)))
    }

    public var key: String { "\(self)" }
}
