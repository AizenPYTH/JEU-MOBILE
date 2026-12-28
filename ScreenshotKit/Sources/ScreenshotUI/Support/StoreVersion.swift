#if os(iOS)
import Observation
import UIKit
import CaseEngine

/// « Mise à jour disponible »: the only connection the game opens itself. It asks Apple which version
/// is on the App Store, once a day at most, and sends nothing about the player or the game's progress.
/// Offline, or if the answer is not understood, nothing is shown and nothing is said.
@MainActor
@Observable
final class StoreVersion {
    static let shared = StoreVersion()

    /// The version to offer, or nil.
    private(set) var offered: AppVersion?

    static var installed: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    }

    private static let appID = "6815301974"

    private struct Answer: Decodable {
        struct App: Decodable {
            var version: String
            var minimumOsVersion: String?
        }
        var results: [App]
    }

    /// What is already known first; then, once a day, the App Store.
    func refresh(now: Date = .now) async {
        if let forced = UITestHooks.storeVersion {
            offer(forced, requiredSystem: nil)
            return
        }
        let defaults = UserDefaults.standard
        offer(defaults.string(forKey: Preferences.storeVersionKey), requiredSystem: defaults.string(forKey: Preferences.storeSystemKey))
        guard !UITestHooks.isTesting,
              UpdateNotice.shouldAsk(lastAsked: defaults.object(forKey: Preferences.storeAskedKey) as? Date, now: now) else { return }
        guard let app = await Self.ask() else { return }
        defaults.set(now, forKey: Preferences.storeAskedKey)
        defaults.set(app.version, forKey: Preferences.storeVersionKey)
        defaults.set(app.minimumOsVersion, forKey: Preferences.storeSystemKey)
        offer(app.version, requiredSystem: app.minimumOsVersion)
    }

    private func offer(_ version: String?, requiredSystem: String?) {
        offered = UpdateNotice.offered(store: version, requiredSystem: requiredSystem,
                                       installed: Self.installed, system: UIDevice.current.systemVersion)
    }

    /// The iPhone's country, then France: the game is not on every App Store.
    private static func ask() async -> Answer.App? {
        let country = Locale.current.region?.identifier.lowercased() ?? "fr"
        for store in country == "fr" ? ["fr"] : [country, "fr"] {
            guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(appID)&country=\(store)") else { continue }
            let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
            guard let (data, _) = try? await URLSession(configuration: .ephemeral).data(for: request),
                  let answer = try? JSONDecoder().decode(Answer.self, from: data) else { continue }
            if let app = answer.results.first { return app }
        }
        return nil
    }
}
#endif
