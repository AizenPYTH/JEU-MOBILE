import Foundation

/// A version number (« 1.4.0 »): compared number by number, a missing number counts as 0.
public struct AppVersion: Comparable, Sendable, CustomStringConvertible {
    public let numbers: [Int]

    /// nil when the text is not a version number.
    public init?(_ text: String) {
        let parts = text.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: ".", omittingEmptySubsequences: false)
        let numbers = parts.compactMap { part in part.allSatisfy(\.isNumber) ? Int(part) : nil }
        guard !numbers.isEmpty, numbers.count == parts.count else { return nil }
        self.numbers = numbers
    }

    private func number(_ index: Int) -> Int { index < numbers.count ? numbers[index] : 0 }

    private static func compare(_ a: AppVersion, _ b: AppVersion) -> Int {
        for index in 0..<max(a.numbers.count, b.numbers.count) where a.number(index) != b.number(index) {
            return a.number(index) < b.number(index) ? -1 : 1
        }
        return 0
    }

    public static func == (a: AppVersion, b: AppVersion) -> Bool { compare(a, b) == 0 }
    public static func < (a: AppVersion, b: AppVersion) -> Bool { compare(a, b) < 0 }

    /// « 1.4 » for 1.4.0: the last zeros are not shown (« 2.0 » keeps its own).
    public var description: String {
        var shown = numbers
        while shown.count > 2, shown.last == 0 { shown.removeLast() }
        return shown.map(String.init).joined(separator: ".")
    }
}

/// « Mise à jour disponible » on the Bureau.
public enum UpdateNotice {
    /// The version to offer: newer than the installed one, and this iPhone can run it. nil: nothing to say.
    public static func offered(store: String?, requiredSystem: String?, installed: String, system: String) -> AppVersion? {
        guard let store = store.flatMap(AppVersion.init), let mine = AppVersion(installed), store > mine else { return nil }
        if let required = requiredSystem.flatMap(AppVersion.init), let system = AppVersion(system), system < required { return nil }
        return store
    }

    /// The App Store is asked once a day at most (and again if the clock went back).
    public static func shouldAsk(lastAsked: Date?, now: Date) -> Bool {
        guard let lastAsked else { return true }
        let elapsed = now.timeIntervalSince(lastAsked)
        return elapsed < 0 || elapsed >= 86_400
    }
}

/// « Quoi de neuf »: once after an update, never to a new player.
public enum WhatsNew {
    /// `lastSeen` is the version whose news was shown (or the version first installed); nil before 1.4.
    public static func isDue(installed: String, news: String, lastSeen: String?, returning: Bool) -> Bool {
        guard let mine = AppVersion(installed), let news = AppVersion(news), mine >= news else { return false }
        guard let seen = lastSeen.flatMap(AppVersion.init) else { return returning }
        return seen < news
    }
}
