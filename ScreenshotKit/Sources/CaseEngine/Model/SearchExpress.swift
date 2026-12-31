import Foundation

/// « Alerte express »: searches written on the spot, one after the other, harder and harder, until a team
/// is sent to the wrong place. Every place of a town has a few plain facts (its bank, whether it is indoors,
/// open late, lit…); each trace settles one of them. The texts are templates of the app, in both languages.
public struct ExpressRound: Equatable, Sendable {
    /// One plain fact of a place.
    public enum Fact: String, CaseIterable, Sendable {
        /// On the north bank of the river.
        case north
        /// Close to the tram line.
        case tram
        /// Indoors.
        case indoors
        /// Still open after 20:00.
        case late
        /// One pays to get in.
        case paid
    }

    public struct Place: Equatable, Sendable, Identifiable {
        public var id: Int
        /// Which name of the app's list.
        public var template: ExpressTemplate
        public var facts: Set<Fact>
        public var x: Double
        public var y: Double
    }

    public struct Trace: Equatable, Sendable, Identifiable {
        public var id: Int { ExpressRound.Fact.allCases.firstIndex(of: fact) ?? 0 }
        public var fact: Fact
        /// The answer has this fact, or does not.
        public var holds: Bool
        /// Which wording (0, 1 or 2).
        public var wording: Int
    }

    /// 1, 2, 3…
    public var number: Int
    public var places: [Place]
    public var traces: [Trace]
    public var answer: Int
    /// Seconds to decide.
    public var seconds: Int

    public func isExcluded(_ place: Place, by trace: Trace) -> Bool { place.facts.contains(trace.fact) != trace.holds }
    public var remaining: [Place] { places.filter { place in !traces.contains { isExcluded(place, by: $0) } } }
}

/// The places of « Alerte express »: what each kind is, whatever the town.
public enum ExpressTemplate: String, CaseIterable, Sendable {
    case library, cinema, station, pool, garden, stadium, cafe, museum, market, church, skatepark, laundry, bowling, quay, gym, gallery

    /// What the kind of place imposes; the bank and the tram are drawn.
    var fixed: Set<ExpressRound.Fact> {
        switch self {
        case .library: [.indoors]
        case .cinema: [.indoors, .late, .paid]
        case .station: [.indoors, .late]
        case .pool: [.indoors, .paid]
        case .garden: []
        case .stadium: [.paid]
        case .cafe: [.indoors, .late]
        case .museum: [.indoors, .paid]
        case .market: []
        case .church: [.indoors]
        case .skatepark: [.late]
        case .laundry: [.indoors, .late]
        case .bowling: [.indoors, .late, .paid]
        case .quay: [.late]
        case .gym: [.indoors, .late, .paid]
        case .gallery: [.indoors]
        }
    }
}

public enum ExpressGenerator {
    /// The same number and the same seed always give the same round.
    public static func round(_ number: Int, seed: UInt64) -> ExpressRound {
        var random = SplitMix(state: seed &+ UInt64(number) &* 0x9E37_79B9_7F4A_7C15)
        let count = min(8, 4 + (number - 1) / 2)
        while true {
            if let round = attempt(number, count: count, random: &random) { return round }
        }
    }

    private static let grid: [(x: Double, y: Double)] = [
        (0.16, 0.14), (0.40, 0.18), (0.64, 0.13), (0.86, 0.20), (0.14, 0.36), (0.50, 0.38), (0.80, 0.40),
        (0.16, 0.66), (0.42, 0.68), (0.68, 0.66), (0.88, 0.70), (0.26, 0.88), (0.54, 0.90), (0.80, 0.90),
    ]
    /// North of this line: the river runs along it.
    public static let river = 0.53
    /// The tram line, from top to bottom.
    public static let tram = 0.52

    private static func attempt(_ number: Int, count: Int, random: inout SplitMix) -> ExpressRound? {
        let spots = shuffled(grid, &random).prefix(count)
        let templates = shuffled(ExpressTemplate.allCases, &random).prefix(count)
        let places = zip(spots, templates).enumerated().map { index, pair in
            var facts = pair.1.fixed
            if pair.0.y < river { facts.insert(.north) }
            if abs(pair.0.x - tram) < 0.17 { facts.insert(.tram) }
            return ExpressRound.Place(id: index, template: pair.1, facts: facts, x: pair.0.x, y: pair.0.y)
        }
        let answer = places[Int(random.next() % UInt64(count))]
        // The fewest facts that leave the answer alone; then those are the traces.
        let all = ExpressRound.Fact.allCases
        var best: [ExpressRound.Fact]?
        for mask in shuffled(Array(1..<(1 << all.count)), &random) {
            let facts = all.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element)
            let left = places.filter { p in facts.allSatisfy { p.facts.contains($0) == answer.facts.contains($0) } }
            if left.count == 1, facts.count < (best?.count ?? .max) { best = facts }
        }
        // Two traces at least, or there is nothing to put together.
        guard let best, best.count >= 2, best.count <= 4 else { return nil }
        let traces = shuffled(best, &random).map {
            ExpressRound.Trace(fact: $0, holds: answer.facts.contains($0), wording: Int(random.next() % 3))
        }
        return ExpressRound(number: number, places: places, traces: traces, answer: answer.id,
                            seconds: max(20, 50 - (number - 1) * 2))
    }

    private static func shuffled<T>(_ items: [T], _ random: inout SplitMix) -> [T] {
        var items = items
        for i in stride(from: items.count - 1, to: 0, by: -1) { items.swapAt(i, Int(random.next() % UInt64(i + 1))) }
        return items
    }

    struct SplitMix {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }
}
