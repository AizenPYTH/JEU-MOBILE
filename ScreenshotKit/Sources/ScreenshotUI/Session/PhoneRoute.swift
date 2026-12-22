#if os(iOS)
import CaseEngine

/// Navigation inside the seized phone. The home screen is the empty path.
enum PhoneRoute: Hashable, Codable {
    case app(AppID)
    /// Screen 11 — search across the whole phone.
    case search
    case conversation(String, focus: String? = nil)
    case contact(ContactID)
    case photo(String)
    case track(String)
    case calendarEvent(String)
    case note(String)
    case mail(String)
    case browserEntry(String)

    /// The conversation or item opened (a contact can be in several phones).
    var itemID: String? {
        switch self {
        case .conversation(let id, _), .photo(let id), .track(let id), .calendarEvent(let id), .note(let id), .mail(let id),
             .browserEntry(let id): id
        case .app, .search, .contact: nil
        }
    }
}
#endif
