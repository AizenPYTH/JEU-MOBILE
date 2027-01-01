import Foundation

/// The links that open the game at a place: « conclude://disparus », from an event of the App Store.
public enum GameLink: String, CaseIterable, Sendable {
    /// The « Disparus » desk.
    case search = "disparus"
    /// The day's case.
    case daily = "defi"

    public static let scheme = "conclude"

    /// nil for anything else: the game then simply opens.
    public init?(_ url: URL) {
        guard url.scheme?.lowercased() == Self.scheme, let place = url.host?.lowercased() else { return nil }
        self.init(rawValue: place)
    }

    public var url: URL { URL(string: "\(Self.scheme)://\(rawValue)")! }
}
