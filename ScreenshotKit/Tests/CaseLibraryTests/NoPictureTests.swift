import Foundation
import Testing
import CaseEngine
import CaseLibrary

/// The phones show no picture (decision of the project owner): no real photo, no AI image, no drawing.
/// A photo is a card of text, so whatever a clue relied on has to be written.
@Suite("No picture in the phones")
struct NoPictureTests {
    static let sources = LegacyWordsTests.repositoryRoot.appendingPathComponent("ScreenshotKit/Sources")

    @Test func noPictureFileNorPainter() throws {
        let walker = FileManager.default.enumerator(at: Self.sources, includingPropertiesForKeys: nil)
        var scanned = 0
        while let url = walker?.nextObject() as? URL {
            #expect(!url.path.contains("Art.xcassets/Photos"), "\(url.lastPathComponent)")
            #expect(!url.lastPathComponent.contains("_photo_"), "\(url.lastPathComponent)")
            guard url.pathExtension == "swift" else { continue }
            scanned += 1
            let text = try String(contentsOf: url, encoding: .utf8)
            for word in ["GeneratedPhoto", "PhotoPainter", "PhotoCredits"] {
                #expect(!text.contains(word), "\(url.lastPathComponent) uses \(word)")
            }
        }
        #expect(scanned > 50)
    }

    /// Offline: the game has no server and never opens a connection of its own.
    @Test func theGameOpensNoConnection() throws {
        let walker = FileManager.default.enumerator(at: Self.sources, includingPropertiesForKeys: nil)
        while let url = walker?.nextObject() as? URL {
            guard url.pathExtension == "swift" else { continue }
            #expect(!(try String(contentsOf: url, encoding: .utf8)).contains("URLSession"), "\(url.lastPathComponent)")
        }
    }

    @Test func everyPhotoReadsAsText() throws {
        for file in try CaseLibrary.loadCases() {
            for photo in file.devices.flatMap(\.photos) {
                #expect(photo.caption.count >= 8, "\(file.id)/\(photo.id): no caption")
                #expect(photo.details.count >= 8, "\(file.id)/\(photo.id): nothing to read after the analysis")
                let isText = [.document, .screenshot].contains(photo.style ?? .standard)
                #expect(!isText || !(photo.lines ?? []).isEmpty, "\(file.id)/\(photo.id): a document without its text")
                #expect(photo.scene != "screenshot" || photo.source != .camera, "\(file.id)/\(photo.id): a screenshot is not a camera photo")
            }
        }
    }

    /// The photo list stays short enough to read, and most of it is not evidence.
    @Test func thePhotoListIsReadableAndNoisy() throws {
        for file in try CaseLibrary.loadCases() {
            let photos = file.devices.flatMap(\.photos)
            let evidence = Set(file.evidence.flatMap(\.refs).filter { $0.kind == .photo || $0.kind == .photoInfo }.map(\.id))
            let noise = Double(photos.filter { !evidence.contains($0.id) }.count) / Double(max(1, photos.count))
            #expect(photos.count <= 36, "\(file.id): \(photos.count) photos")
            #expect(noise > 0.7, "\(file.id): only \(Int(noise * 100)) % of the photos are noise")
        }
    }

    /// Clues #001, #002 and #004 used to be visible: they are written, and the caption gives nothing away.
    @Test func visualCluesAreWrittenBehindTheAnalysis() throws {
        let cases = try CaseLibrary.loadCases()
        for (id, photo, clue) in [("case_001", "p_emma_couch", "jour"), ("case_002", "p_pocket_0309", "parquet clair"),
                                  ("case_003", "p_louise_0214", "allumé"), ("case_004", "p_vitrine_1752", "41 perles")] {
            let file = try #require(cases.first { $0.id == id })
            let found = try #require(file.devices.flatMap(\.photos).first { $0.id == photo })
            #expect(found.details.contains(clue), "\(id)/\(photo)")
            #expect(!found.caption.contains(clue) || id == "case_003", "\(id)/\(photo): the caption gives the clue away")
        }
    }
}
