/// When the App Store review request may be shown: once per install, right after the player solved an
/// investigation, from the second one on. Never after a failure, never for a replay of the same case.
public enum ReviewPrompt {
    public static let solvedCasesNeeded = 2

    /// - Parameters:
    ///   - solvedCases: how many different investigations are solved, the last one included.
    ///   - justSolved: the investigation just filed was solved.
    ///   - alreadyAsked: the request was already made on this device.
    public static func isDue(solvedCases: Int, justSolved: Bool, alreadyAsked: Bool) -> Bool {
        justSolved && !alreadyAsked && solvedCases >= solvedCasesNeeded
    }
}
