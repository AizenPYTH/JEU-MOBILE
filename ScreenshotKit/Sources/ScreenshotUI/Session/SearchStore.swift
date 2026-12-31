#if os(iOS)
import Foundation
import CaseEngine
import CaseLibrary

/// « Avis de recherche » on this phone: the levels, the stars and the search in progress. No account, no server.
@MainActor
enum SearchStore {
    private static let key = "conclude.search"

    /// nil if the file cannot be read: the mode is simply not there.
    static let catalog: SearchCatalog? = {
        guard let catalog = try? CaseLibrary.loadSearch(english: L10n.english), !catalog.levels.isEmpty else { return nil }
        return catalog
    }()

    static func load() -> SearchProgress {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(SearchProgress.self, from: $0) } ?? SearchProgress()
    }

    static func save(_ progress: SearchProgress) {
        if let data = try? JSONEncoder().encode(progress) { UserDefaults.standard.set(data, forKey: key) }
    }

    static func reset() { UserDefaults.standard.removeObject(forKey: key) }

    /// « N° 7 »: the place of a level in the list.
    static func number(of level: SearchLevel) -> Int {
        (catalog?.levels.firstIndex { $0.id == level.id } ?? 0) + 1
    }
}
#endif
