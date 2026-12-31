#if os(iOS)
import SwiftUI
import UIKit
import CaseEngine

/// Real images delivered by the art team (`Resources/Art.xcassets`), found by name only — no case data
/// refers to them. Every lookup can fail: the views then keep their current rendering (initials).
///
/// Names (handoff « Pack personnages » §7):
///   portrait_<NNN>_<contactId>   case file ID photo — paper only
///   avatar_<NNN>_<contactId>     the same photo cropped on the face — inside the phone only
///   photo_<NNN>_<photoId>        a photo of the seized phone (scripts/images/gen_images.py)
///   player_<elise|vincent>_<a|b>, npc_lacaze
/// `<NNN>` = case number on 3 digits, `<contactId>` = the contact's id in the case (`me` = the owner).
@MainActor
enum ArtLibrary {
    static func portraitName(case number: Int, contact id: ContactID) -> String {
        "portrait_\(dossierNumber(number))_\(id)"
    }

    static func avatarName(case number: Int, contact id: ContactID) -> String {
        "avatar_\(dossierNumber(number))_\(id)"
    }

    /// The photo of Élise Morel or Vincent Delmas in the story mode, where names can be changed: a
    /// player who kept a starting model has its photo, any other name keeps its initials.
    static func investigator(named name: String?) -> UIImage? {
        guard let id = PlayerID.allCases.first(where: { $0.fullName == name }) else { return nil }
        return image("player_\(id.rawValue)_a")
    }

    /// The case file photo of a contact, if delivered.
    static func portrait(case number: Int?, contact: Contact?) -> UIImage? {
        guard let number, let contact else { return nil }
        return image(portraitName(case: number, contact: contact.id))
    }

    /// What the case is about when it is not a person (the stolen necklace of #004).
    static func subject(case number: Int) -> UIImage? {
        image("subject_\(dossierNumber(number))")
    }

    /// The phone avatar of a contact, if delivered.
    static func avatar(case number: Int?, contact: Contact?) -> UIImage? {
        guard let number, let contact else { return nil }
        return image(avatarName(case: number, contact: contact.id))
    }

    /// The picture of a photo of the seized phone, if there is one: documents and screenshots are text.
    static func photo(case number: Int?, _ photo: Photo) -> UIImage? {
        guard let number, photo.lines?.isEmpty ?? true else { return nil }
        return image("photo_\(dossierNumber(number))_\(photo.id)")
    }

    /// Launch: the textures seen first.
    static let launchNames = ["tex_paper_grain", "tex_kraft_fibers"]

    /// Decodes the named pictures ahead of display, in order, one per main-actor turn, so the screen
    /// that shows them first does not stutter. Missing ones are remembered as missing (initials);
    /// a name already warmed is skipped.
    static func warmUp(names: [String]) async {
        for name in names where !prepared.contains(name) {
            prepared.insert(name)
            guard let image = image(name) else { continue }
            if let ready = image.preparingForDisplay() { cache[name] = ready }
            await Task.yield()
        }
    }

    private static var cache: [String: UIImage] = [:]
    private static var missing: Set<String> = []
    /// Names already decoded ahead of display (or found missing).
    private static var prepared: Set<String> = []

    static func image(_ name: String) -> UIImage? {
        if let hit = cache[name] { return hit }
        if missing.contains(name) { return nil }
        guard let image = UIImage(named: name, in: .module, with: nil) else {
            missing.insert(name)
            return nil
        }
        cache[name] = image
        return image
    }
}

private struct CaseNumberKey: EnvironmentKey {
    static let defaultValue: Int? = nil
}

extension EnvironmentValues {
    /// The case on screen, so a portrait can find `portrait_<NNN>_<contactId>`.
    var caseNumber: Int? {
        get { self[CaseNumberKey.self] }
        set { self[CaseNumberKey.self] = newValue }
    }
}
#endif
