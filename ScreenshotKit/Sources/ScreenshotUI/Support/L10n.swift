#if os(iOS)
import Foundation

/// Interface strings from the String Catalog (`Resources/Localizable.xcstrings`), French first, English too.
/// The content of the cases, the riddles and the story follows the same language (`english`).
enum L10n {
    /// The language the interface is shown in: the phone's, or French when it is neither.
    static let english = Bundle.module.preferredLocalizations.first?.hasPrefix("en") == true

    /// Between a name and what is said: a space before it in French only.
    static let colon = english ? ": " : " : "

    /// « words » in French, "words" in English.
    static func quoted(_ text: String) -> String { english ? "\"\(text)\"" : "« \(text) »" }

    static func t(_ key: String) -> String {
        String(localized: String.LocalizationValue(key), bundle: .module)
    }

    /// Formatted string. Goes through NSLocalizedString + localizedStringWithFormat so that the
    /// catalog's plural variations ("1 manquée" / "3 manquées") are chosen from the arguments.
    static func f(_ key: String, _ arguments: any CVarArg...) -> String {
        let format = NSLocalizedString(key, bundle: .module, comment: "")
        return withVaList(arguments) { NSString(format: format, locale: Locale.current, arguments: $0) as String }
    }
}
#endif
