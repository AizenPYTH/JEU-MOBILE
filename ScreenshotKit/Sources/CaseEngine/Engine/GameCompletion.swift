import Foundation

/// The thank-you screen: once, when the last investigation still open has just been solved.
public enum GameCompletion {
    /// - Parameters:
    ///   - cases: the investigations of this version.
    ///   - solved: the ones solved so far, the last one included.
    ///   - justSolved: the investigation just filed as solved (nil after a wrong conclusion).
    ///   - alreadyShown: the screen was already shown on this device.
    public static func thanksDue(cases: Set<String>, solved: Set<String>, justSolved: String?, alreadyShown: Bool) -> Bool {
        guard let justSolved, cases.contains(justSolved), !alreadyShown else { return false }
        return cases.isSubset(of: solved)
    }
}
