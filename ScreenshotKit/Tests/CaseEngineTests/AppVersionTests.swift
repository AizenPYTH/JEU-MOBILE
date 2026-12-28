import Foundation
import Testing
@testable import CaseEngine

@Suite("Update notice and news")
struct AppVersionTests {
    @Test func versionsAreComparedNumberByNumber() throws {
        let v = { (text: String) in try #require(AppVersion(text)) }
        #expect(try v("1.10.0") > v("1.9.9"))
        #expect(try v("1.4") == v("1.4.0"))
        #expect(try v("2.0") > v("1.99.1"))
        #expect(try v("1.4.0").description == "1.4")
        #expect(try v("1.4.1").description == "1.4.1")
        #expect(try v("2.0.0").description == "2.0")
        for text in ["", "1.", "1.4b", "bientôt", "-1.2"] { #expect(AppVersion(text) == nil, "\(text)") }
    }

    @Test func theBannerIsOnlyForANewerVersionThisPhoneCanRun() {
        func offered(_ store: String?, _ required: String? = "17.0", mine: String = "1.4.0", system: String = "17.2") -> String? {
            UpdateNotice.offered(store: store, requiredSystem: required, installed: mine, system: system)?.description
        }
        #expect(offered("1.5.0") == "1.5")
        #expect(offered("1.4.0") == nil)
        #expect(offered("1.3.0") == nil) // being reviewed, or a test build: the App Store is behind
        #expect(offered(nil) == nil)
        #expect(offered("n'importe quoi") == nil)
        #expect(offered("1.5.0", "18.0") == nil)
        #expect(offered("1.5.0", nil) == "1.5")
    }

    @Test func theAppStoreIsAskedOnceADay() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        #expect(UpdateNotice.shouldAsk(lastAsked: nil, now: now))
        #expect(!UpdateNotice.shouldAsk(lastAsked: now.addingTimeInterval(-3600), now: now))
        #expect(UpdateNotice.shouldAsk(lastAsked: now.addingTimeInterval(-90_000), now: now))
        #expect(UpdateNotice.shouldAsk(lastAsked: now.addingTimeInterval(500_000), now: now))
    }

    @Test func theNewsIsShownOnceAndNeverToANewPlayer() {
        func due(_ installed: String, _ seen: String?, returning: Bool) -> Bool {
            WhatsNew.isDue(installed: installed, news: "1.4", lastSeen: seen, returning: returning)
        }
        #expect(due("1.4.0", nil, returning: true)) // comes from 1.3
        #expect(!due("1.4.0", nil, returning: false)) // first install
        #expect(!due("1.4.0", "1.4.0", returning: true))
        #expect(!due("1.4.1", "1.4.0", returning: true)) // a correction brings no news page
        #expect(due("1.5.0", "1.3.0", returning: true))
        #expect(!due("1.3.1", nil, returning: true))
    }
}
