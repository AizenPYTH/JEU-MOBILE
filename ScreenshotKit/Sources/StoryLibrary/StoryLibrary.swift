import Foundation
import StoryEngine

/// The story shipped with the game (JSON in `Resources/Story`): characters, NPCs, rooms, campaign,
/// scenes. To add content: edit or add JSON, run the tests / CaseLint (docs/story/).
public enum StoryLibrary {
    public static var directory: URL { directory() }

    /// `StoryEn` is written by `scripts/translate.py build` from the French files.
    public static func directory(english: Bool = false) -> URL {
        Bundle.module.url(forResource: english ? "StoryEn" : "Story", withExtension: nil)!
    }

    public static func load(english: Bool = false) throws -> StoryContent {
        try StoryContent.load(from: directory(english: english))
    }
}
