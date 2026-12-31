import Foundation

/// AVIS DE RECHERCHE: someone has disappeared, a plan of the town, a handful of places. The player asks for
/// a few traces (never all of them), strikes out the places they exclude, and sends the team. The levels
/// are data (`Resources/Search/search.json`, written by scripts/search/gen_search.py).
public struct SearchLevel: Codable, Sendable, Identifiable, Hashable {
    public var id: String
    /// 1 to 4.
    public var sector: Int
    /// The missing person.
    public var name: String
    /// The name on the small card of the list: « Inès », « Agnès » for Sœur Agnès, « Lila et Jules ».
    public var shortName: String {
        var words = name.split(separator: " ")
        // A title is no first name.
        if words.count > 1, ["Dr", "Sœur", "Commissaire", "Superintendent"].contains(words[0]) { words.removeFirst() }
        if words.count > 3, words[1].first?.isLowercase == true { return words.prefix(3).joined(separator: " ") }
        return words.first.map(String.init) ?? name
    }
    public var age: Int
    /// « Vue pour la dernière fois à 17 h 40, devant l'école. »
    public var lastSeen: String
    public var story: String
    public var places: [SearchPlace]
    public var traces: [SearchTrace]
    /// How many traces can be asked for.
    public var budget: Int
    /// The place where the person is.
    public var answer: String
    /// Shown once it is over: what happened, and why it could only be there.
    public var ending: String
    /// The plan's river, from edge to edge (0…1 coordinates).
    public var river: [SearchPoint]?
    /// The railway.
    public var rail: [SearchPoint]?
}

public struct SearchPoint: Codable, Sendable, Hashable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public struct SearchPlace: Codable, Sendable, Identifiable, Hashable {
    public enum Kind: String, Codable, Sendable, CaseIterable {
        case home, station, shop, park, school, sport, culture, water, work, snack, night, care, worship, parking, farm
    }

    public var id: String
    public var name: String
    public var kind: Kind
    /// One line: opening hours, what one finds there.
    public var note: String
    public var x: Double
    public var y: Double

    public init(id: String, name: String, kind: Kind, note: String, x: Double, y: Double) {
        self.id = id
        self.name = name
        self.kind = kind
        self.note = note
        self.x = x
        self.y = y
    }
}

public struct SearchTrace: Codable, Sendable, Identifiable, Hashable {
    public enum Kind: String, Codable, Sendable, CaseIterable {
        case antenna, card, camera, ticket, badge, message, photo, bike, web, meter, call
        /// Said by someone: the only kinds that may be wrong.
        case witness, relative

        public var isHuman: Bool { self == .witness || self == .relative }
    }

    public struct Zone: Codable, Sendable, Hashable {
        public var x: Double
        public var y: Double
        public var r: Double

        public init(x: Double, y: Double, r: Double) {
            self.x = x
            self.y = y
            self.r = r
        }

        public func contains(_ place: SearchPlace) -> Bool {
            ((place.x - x) * (place.x - x) + (place.y - y) * (place.y - y)).squareRoot() <= r
        }
    }

    public var id: String
    public var kind: Kind
    /// What the player reads before asking: who or what it comes from.
    public var source: String
    /// What it says.
    public var text: String
    /// The places it excludes (never shown before the end).
    public var rulesOut: [String]
    /// Why, in one sentence (the end).
    public var why: String
    /// Someone who is wrong in good faith, or who lies: contradicted by a machine.
    public var mistaken: Bool?
    /// Drawn on the plan once asked for.
    public var zone: Zone?

    public init(id: String, kind: Kind, source: String, text: String, rulesOut: [String], why: String,
                mistaken: Bool? = nil, zone: Zone? = nil) {
        self.id = id
        self.kind = kind
        self.source = source
        self.text = text
        self.rulesOut = rulesOut
        self.why = why
        self.mistaken = mistaken
        self.zone = zone
    }
}

public struct SearchCatalog: Codable, Sendable {
    public var schema: Int
    public var levels: [SearchLevel]

    public func sector(_ number: Int) -> [SearchLevel] { levels.filter { $0.sector == number } }
    public var sectors: [Int] { Array(Set(levels.map(\.sector))).sorted() }
}

/// The search in the player's hands.
public struct SearchPlay: Codable, Sendable, Equatable {
    public static let maxStars = 3
    /// Teams that can be sent.
    public static let teams = 2

    public var levelID: String
    /// Traces asked for, in order.
    public var asked: [String] = []
    /// Places struck out by the player.
    public var struck: Set<String> = []
    /// Places searched, in order.
    public var sent: [String] = []
    public var found = false

    public init(levelID: String) { self.levelID = levelID }

    public var isOver: Bool { found || sent.count >= Self.teams }
    public var teamsLeft: Int { isOver ? 0 : Self.teams - sent.count }
    public func tracesLeft(in level: SearchLevel) -> Int { max(0, level.budget - asked.count) }

    @discardableResult
    public mutating func ask(_ trace: String, in level: SearchLevel) -> Bool {
        guard !isOver, tracesLeft(in: level) > 0, !asked.contains(trace), level.traces.contains(where: { $0.id == trace }) else { return false }
        asked.append(trace)
        return true
    }

    /// A place already searched stays struck out.
    public mutating func toggleStrike(_ place: String) {
        guard !isOver, !sent.contains(place) else { return }
        if struck.remove(place) == nil { struck.insert(place) }
    }

    @discardableResult
    public mutating func send(to place: String, in level: SearchLevel) -> Bool {
        guard !isOver, !sent.contains(place), level.places.contains(where: { $0.id == place }) else { return false }
        sent.append(place)
        found = place == level.answer
        if !found { struck.insert(place) }
        return true
    }

    /// 3: found at once with a trace to spare; 2: found at once; 1: found by the second team; 0: not found.
    /// Once the solution has been read, the same search is worth one star at most.
    public func stars(in level: SearchLevel, alreadyExplained: Bool) -> Int {
        guard found else { return 0 }
        if alreadyExplained || sent.count > 1 { return 1 }
        return tracesLeft(in: level) > 0 ? Self.maxStars : 2
    }
}

/// What is kept of the searches.
public struct SearchProgress: Codable, Sendable, Equatable {
    /// Best stars by level (0: played, not found).
    public var stars: [String: Int] = [:]
    /// The search in progress.
    public var current: SearchPlay?
    /// Levels finished: dates, for the activity and the week's objectives.
    public var log: [Entry] = []
    /// « Alerte express »: the best series, and the games played.
    public var expressBest = 0
    public var expressGames = 0

    public struct Entry: Codable, Sendable, Equatable {
        public var level: String
        public var date: Date
        public var stars: Int
        public init(level: String, date: Date, stars: Int) {
            self.level = level
            self.date = date
            self.stars = stars
        }
    }

    public init() {}

    /// Read again from an older or a newer save: a missing field is an empty one.
    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        stars = try c.decodeIfPresent([String: Int].self, forKey: .stars) ?? [:]
        current = try? c.decodeIfPresent(SearchPlay.self, forKey: .current)
        log = try c.decodeIfPresent([Entry].self, forKey: .log) ?? []
        expressBest = try c.decodeIfPresent(Int.self, forKey: .expressBest) ?? 0
        expressGames = try c.decodeIfPresent(Int.self, forKey: .expressGames) ?? 0
    }

    public var totalStars: Int { stars.values.reduce(0, +) }
    public func isDone(_ level: String) -> Bool { stars[level] != nil }
    /// The explanation of a level is known once it was finished, found or not.
    public func isExplained(_ level: String) -> Bool { isDone(level) }

    /// Stars asked to open a sector: one per level of the sectors before. Every level finished gives one at
    /// least once it is found, so nobody is ever stuck.
    public static func starsNeeded(for sector: Int, in catalog: SearchCatalog) -> Int {
        catalog.levels.filter { $0.sector < sector }.count
    }

    public func isOpen(sector: Int, in catalog: SearchCatalog) -> Bool {
        totalStars >= Self.starsNeeded(for: sector, in: catalog)
    }

    /// A level is open when its sector is, and the one before it in the sector was finished.
    public func isOpen(_ level: SearchLevel, in catalog: SearchCatalog) -> Bool {
        guard isOpen(sector: level.sector, in: catalog) else { return false }
        let sector = catalog.sector(level.sector)
        guard let index = sector.firstIndex(where: { $0.id == level.id }), index > 0 else { return true }
        return isDone(level.id) || isDone(sector[index - 1].id)
    }

    /// The next level to play: in progress, else not finished, else the first without three stars.
    public func next(in catalog: SearchCatalog) -> SearchLevel? {
        if let current, !current.isOver, let level = catalog.levels.first(where: { $0.id == current.levelID }) { return level }
        return catalog.levels.first { isOpen($0, in: catalog) && !isDone($0.id) }
            ?? catalog.levels.first { isOpen($0, in: catalog) && (stars[$0.id] ?? 0) == 0 }
            ?? catalog.levels.first { isOpen($0, in: catalog) && (stars[$0.id] ?? 0) < SearchPlay.maxStars }
    }

    /// Records a finished search; returns its stars.
    @discardableResult
    public mutating func record(_ play: SearchPlay, level: SearchLevel, date: Date) -> Int {
        let result = play.stars(in: level, alreadyExplained: isExplained(level.id))
        stars[level.id] = max(stars[level.id] ?? 0, result)
        log.append(Entry(level: level.id, date: date, stars: result))
        if current?.levelID == level.id { current = nil }
        return result
    }
}

public enum SearchValidator {
    /// The traces a careful player keeps: a person contradicted by a machine is left aside.
    static func remaining(_ level: SearchLevel, after traces: [SearchTrace]) -> Set<String> {
        let out = Set(traces.filter { $0.mistaken != true }.flatMap(\.rulesOut))
        return Set(level.places.map(\.id)).subtracting(out)
    }

    /// The fewest traces that leave the answer alone.
    public static func fewestTraces(_ level: SearchLevel) -> Int? {
        let useful = level.traces.filter { $0.mistaken != true && !$0.rulesOut.isEmpty }
        var best: Int?
        for mask in 0..<(1 << useful.count) where mask.nonzeroBitCount < (best ?? .max) {
            let chosen = useful.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element)
            if remaining(level, after: chosen) == [level.answer] { best = chosen.count }
        }
        return best
    }

    public static func validate(_ catalog: SearchCatalog) -> [String] {
        var issues: [String] = []
        if Set(catalog.levels.map(\.id)).count != catalog.levels.count { issues.append("two levels share an id") }
        for level in catalog.levels {
            func fail(_ text: String) { issues.append("\(level.id): \(text)") }
            let places = Set(level.places.map(\.id))
            if places.count != level.places.count { fail("two places share an id") }
            if Set(level.traces.map(\.id)).count != level.traces.count { fail("two traces share an id") }
            if !places.contains(level.answer) { fail("the answer is not on the plan") }
            if level.traces.count <= level.budget { fail("every trace can be asked for: nothing to choose") }
            for text in [level.name, level.lastSeen, level.story, level.ending] where text.isEmpty { fail("empty text") }
            for place in level.places {
                if place.name.isEmpty || place.note.isEmpty { fail("\(place.id): empty text") }
                if !(0.06...0.94).contains(place.x) || !(0.06...0.94).contains(place.y) { fail("\(place.id) is off the plan") }
                for other in level.places where other.id < place.id {
                    let gap = ((other.x - place.x) * (other.x - place.x) + (other.y - place.y) * (other.y - place.y)).squareRoot()
                    if gap < 0.17 { fail("\(place.id) and \(other.id) touch on the plan") }
                }
            }
            for trace in level.traces {
                if trace.source.isEmpty || trace.text.isEmpty || trace.why.isEmpty { fail("\(trace.id): empty text") }
                if !Set(trace.rulesOut).isSubset(of: places) { fail("\(trace.id) excludes an unknown place") }
                if trace.mistaken == true {
                    if !trace.kind.isHuman { fail("\(trace.id): a machine is never wrong") }
                    if !trace.rulesOut.contains(level.answer) { fail("\(trace.id) is mistaken but harms nothing") }
                } else if trace.rulesOut.contains(level.answer) {
                    fail("\(trace.id) excludes the answer")
                }
                if trace.rulesOut.count >= level.places.count - 1, trace.mistaken != true { fail("\(trace.id) gives the answer alone") }
                if let zone = trace.zone {
                    let outside = Set(level.places.filter { !zone.contains($0) }.map(\.id))
                    if outside != Set(trace.rulesOut) { fail("\(trace.id): the zone on the plan does not say the same thing (\(outside.sorted()))") }
                }
            }
            if remaining(level, after: level.traces) != [level.answer] { fail("several places remain: \(remaining(level, after: level.traces).sorted())") }
            switch fewestTraces(level) {
            case nil: fail("cannot be solved")
            case let n?: if n > level.budget - 1 { fail("three stars are impossible (\(n) traces needed, \(level.budget) allowed)") }
            }
        }
        return issues
    }
}
