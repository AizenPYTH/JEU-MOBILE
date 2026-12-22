import Foundation
import Testing

/// 1.0 is entirely free: no purchase code, no store configuration, no promise about it.
@Suite("Free release")
struct FreeReleaseTests {
    private var root: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    private func files(in folders: [String], ending suffixes: [String]) -> [URL] {
        folders.flatMap { folder -> [URL] in
            let all = FileManager.default.enumerator(at: root.appendingPathComponent(folder), includingPropertiesForKeys: nil)
            return (all?.allObjects as? [URL] ?? []).filter { suffixes.contains($0.pathExtension) }
        }
    }

    @Test func noPurchaseCode() throws {
        let sources = files(in: ["ScreenshotKit/Sources", "Screenshot", "Screenshot.xcodeproj"], ending: ["swift", "storekit", "pbxproj"])
        #expect(sources.count > 50)
        for file in sources {
            #expect(file.pathExtension != "storekit", "\(file.lastPathComponent)")
            let text = try String(contentsOf: file, encoding: .utf8)
            for word in ["Product.products", "Transaction.", "AppStore.sync", "SKPaymentQueue", "SKProduct", "StoreView("] {
                #expect(!text.contains(word), "\(file.lastPathComponent): \(word)")
            }
        }
    }

    /// The studio is Akaito Games everywhere the player or Apple can read it.
    @Test func theStudioIsAkaitoGames() throws {
        let texts = files(in: ["site", "docs/appstore", "ScreenshotKit/Sources", "Screenshot"], ending: ["html", "md", "xcstrings", "swift"])
        for file in texts {
            #expect(!(try String(contentsOf: file, encoding: .utf8)).lowercased().contains("norel"), "\(file.lastPathComponent)")
        }
    }

    @Test func noPromiseAboutThePrice() throws {
        let texts = files(in: ["site", "docs/appstore", "ScreenshotKit/Sources/ScreenshotUI/Resources"], ending: ["html", "md", "xcstrings"])
        #expect(texts.count > 5)
        for file in texts {
            let text = try String(contentsOf: file, encoding: .utf8).lowercased()
            for words in ["gratuit pour toujours", "toujours gratuit", "free forever", "restaurer les achats", "restore purchases", "bientôt disponible"] {
                #expect(!text.contains(words), "\(file.lastPathComponent): \(words)")
            }
        }
    }
}
