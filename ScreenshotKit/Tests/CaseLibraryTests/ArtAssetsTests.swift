import Foundation
import Testing
import CaseEngine
import CaseLibrary

/// The art catalogue (`ScreenshotUI/Resources/Art.xcassets`) is matched to the cases by file name only:
/// `portrait_<NNN>_<contactId>` / `avatar_<NNN>_<contactId>` / `photo_<NNN>_<photoId>`. These tests check that chain —
/// asset present → name → case and contact that exist → right person → right size — so a renamed
/// contact in a case script never leaves an orphan picture. Missing pictures are fine (initials).
@Suite("Art assets")
struct ArtAssetsTests {
    static let catalog = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Sources/ScreenshotUI/Resources/Art.xcassets")

    static let metaNames: Set<String> = ["player_elise_a", "player_elise_b", "player_vincent_a", "player_vincent_b", "npc_lacaze"]
    /// Design assets of the final handoff (logo derivatives §H, stamps and seals, paper textures):
    /// group, file extension and size in pixels.
    static let designAssets: [String: (group: String, ext: String, size: (Int, Int))] = [
        "logo_tile": ("Brand", "png", (564, 564)),
        "akaito_left": ("Brand", "svg", (240, 290)),
        "akaito_right": ("Brand", "svg", (240, 290)),
        "akaito_name": ("Brand", "svg", (240, 290)),
        "stamp_resolu_rouge_marque": ("Stamps", "png", (558, 184)),
        "stamp_confidentiel_rouge_marque": ("Stamps", "png", (996, 184)),
        "stamp_element_cle_rouge_marque": ("Stamps", "png", (923, 184)),
        "stamp_non_resolu_noir_marque": ("Stamps", "png", (850, 184)),
        "stamp_resolu_rouge_marque_en": ("Stamps", "png", (558, 184)),
        "stamp_confidentiel_rouge_marque_en": ("Stamps", "png", (996, 184)),
        "stamp_element_cle_rouge_marque_en": ("Stamps", "png", (994, 184)),
        "stamp_non_resolu_noir_marque_en": ("Stamps", "png", (708, 184)),
        "seal_ben_bleu": ("Stamps", "png", (720, 720)),
        "signature_lacaze_bleu": ("Stamps", "png", (900, 300)),
        "tex_paper_grain": ("Textures", "jpg", (512, 512)),
        "tex_kraft_fibers": ("Textures", "jpg", (512, 512)),
    ]

    struct ImageSet {
        let name: String
        let group: String
        let file: URL
    }

    static func imageSets() throws -> [ImageSet] {
        let fm = FileManager.default
        var sets: [ImageSet] = []
        for group in try fm.contentsOfDirectory(atPath: catalog.path).sorted() {
            let groupURL = catalog.appendingPathComponent(group)
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: groupURL.path, isDirectory: &isDir), isDir.boolValue else { continue }
            for entry in try fm.contentsOfDirectory(atPath: groupURL.path).sorted() where entry.hasSuffix(".imageset") {
                let dir = groupURL.appendingPathComponent(entry)
                let contents = try JSONSerialization.jsonObject(with: Data(contentsOf: dir.appendingPathComponent("Contents.json"))) as? [String: Any]
                let images = contents?["images"] as? [[String: Any]] ?? []
                let filename = try #require(images.first?["filename"] as? String, "\(entry) has no image")
                sets.append(ImageSet(name: String(entry.dropLast(".imageset".count)), group: group, file: dir.appendingPathComponent(filename)))
            }
        }
        return sets
    }

    /// Width × height of a PNG (reads the IHDR chunk).
    static func pngSize(_ url: URL) throws -> (width: Int, height: Int)? {
        let bytes = [UInt8](try Data(contentsOf: url).prefix(24))
        guard bytes.count == 24, bytes[0] == 0x89, bytes[1] == 0x50 else { return nil }
        func int(_ i: Int) -> Int { bytes[i..<i + 4].reduce(0) { $0 << 8 | Int($1) } }
        return (int(16), int(20))
    }

    /// Width × height of a baseline or progressive JPEG (reads the SOF marker).
    static func jpegSize(_ url: URL) throws -> (width: Int, height: Int)? {
        let bytes = [UInt8](try Data(contentsOf: url))
        guard bytes.count > 4, bytes[0] == 0xFF, bytes[1] == 0xD8 else { return nil }
        var i = 2
        while i + 9 < bytes.count {
            guard bytes[i] == 0xFF else { i += 1; continue }
            let marker = bytes[i + 1]
            let length = Int(bytes[i + 2]) << 8 | Int(bytes[i + 3])
            if (0xC0...0xCF).contains(marker), marker != 0xC4, marker != 0xC8, marker != 0xCC {
                return (Int(bytes[i + 7]) << 8 | Int(bytes[i + 8]), Int(bytes[i + 5]) << 8 | Int(bytes[i + 6]))
            }
            i += 2 + length
        }
        return nil
    }

    @Test func everyPictureBelongsToAnExistingPerson() throws {
        let cases = try CaseLibrary.loadCases()
        let sets = try Self.imageSets()
        #expect(!sets.isEmpty)
        let searches = try CaseLibrary.loadSearch(english: false).levels
        for level in searches { #expect(sets.contains { $0.name == "search_\(level.id)" }, "No photo of \(level.name)") }
        for set in sets {
            #expect(FileManager.default.fileExists(atPath: set.file.path), "\(set.name): missing file")
            if let design = Self.designAssets[set.name] {
                #expect(set.group == design.group, "\(set.name) in \(set.group)")
                #expect(set.file.lastPathComponent == set.name + "." + design.ext, "\(set.name): file \(set.file.lastPathComponent)")
                continue
            }
            #expect(set.file.lastPathComponent == set.name + ".jpg", "\(set.name): file \(set.file.lastPathComponent)")
            if Self.metaNames.contains(set.name) {
                #expect(set.group == (set.name.hasPrefix("npc_") ? "NPC" : "Players"), "\(set.name) in \(set.group)")
                continue
            }
            if set.group == "Search" {
                // The notices: one photo for each search of the catalogue.
                #expect(searches.contains { set.name == "search_\($0.id)" }, "\(set.name): no such search")
                continue
            }
            if set.group == "Subjects" {
                #expect(cases.contains { set.name == "subject_" + String(format: "%03d", $0.number) }, "\(set.name): no such case")
                continue
            }
            let parts = set.name.split(separator: "_", maxSplits: 2).map(String.init)
            let groups = ["portrait": "Portraits", "avatar": "Avatars", "photo": "Photos"]
            try #require(parts.count == 3 && groups[parts[0]] != nil, "Unexpected asset name \(set.name)")
            #expect(set.group == groups[parts[0]], "\(set.name) in \(set.group)")
            let file = cases.first { String(format: "%03d", $0.number) == parts[1] }
            let caseFile = try #require(file, "\(set.name): no case #\(parts[1])")
            if parts[0] == "photo" {
                #expect(caseFile.devices.flatMap(\.photos).contains { $0.id == parts[2] }, "\(set.name): no such photo")
                continue
            }
            let contacts = caseFile.devices.flatMap(\.contacts)
            #expect(contacts.contains { $0.id == parts[2] }, "\(set.name): no contact « \(parts[2]) » in case #\(parts[1])")
        }
    }

    @Test func picturesHaveTheirSpecifiedSize() throws {
        for set in try Self.imageSets() {
            if let design = Self.designAssets[set.name] {
                if design.ext == "svg" {
                    let svg = try String(contentsOf: set.file, encoding: .utf8)
                    #expect(svg.contains("viewBox=\"0 0 \(design.size.0) \(design.size.1)\""), "\(set.name)")
                    continue
                }
                let size = try #require(try design.ext == "png" ? Self.pngSize(set.file) : Self.jpegSize(set.file), "\(set.name): unreadable")
                #expect(size.width == design.size.0 && size.height == design.size.1, "\(set.name): \(size.width)×\(size.height)")
                continue
            }
            let size = try #require(try Self.jpegSize(set.file), "\(set.name) is not a JPEG")
            if set.name.hasPrefix("photo_") {
                #expect([size.width, size.height].sorted() == [900, 1200], "\(set.name): \(size.width)×\(size.height)")
                #expect(try Data(contentsOf: set.file).count < 450_000, "\(set.name) is too heavy")
                continue
            }
            let expected = set.name.hasPrefix("avatar_") ? (256, 256) : set.group == "Search" ? (400, 500) : (480, 600)
            #expect(size.width == expected.0 && size.height == expected.1, "\(set.name): \(size.width)×\(size.height)")
        }
    }

    /// Every design asset of the final handoff is in the catalogue.
    @Test func designAssetsAreDelivered() throws {
        let names = Set(try Self.imageSets().map(\.name))
        let missing = Self.designAssets.keys.filter { !names.contains($0) }.sorted()
        #expect(missing.isEmpty, "Missing design assets: \(missing)")
    }

    /// The ids of the photos of a case that have a picture.
    static func pictures(of file: CaseFile) throws -> Set<String> {
        let prefix = "photo_" + String(format: "%03d", file.number) + "_"
        return Set(try imageSets().map(\.name).filter { $0.hasPrefix(prefix) }.map { String($0.dropFirst(prefix.count)) })
    }

    /// Every case is illustrated in full: 11 pictures at most (5 in ALIBI), every photo that is
    /// not a text has its picture, and every suspect has a face, on paper and in the phone.
    @Test func everyCaseIsIllustrated() throws {
        let names = Set(try Self.imageSets().map(\.name))
        for file in try CaseLibrary.loadCases() {
            let pictures = try Self.pictures(of: file)
            #expect(pictures.count <= (file.isAlibi ? 5 : 11), "\(file.id): \(pictures.count) pictures")
            let expected = Set(file.devices.flatMap(\.photos).filter { ($0.lines ?? []).isEmpty }.map(\.id))
            #expect(pictures == expected, "\(file.id): \(pictures.symmetricDifference(expected).sorted())")
            for suspect in file.suspects {
                let key = String(format: "%03d", file.number) + "_" + suspect.contact
                #expect(names.contains("portrait_" + key) && names.contains("avatar_" + key), "\(key)")
            }
        }
    }
}
