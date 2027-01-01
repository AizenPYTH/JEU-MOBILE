import Foundation
import Testing
@testable import CaseEngine

@Suite("Links that open the game")
struct GameLinkTests {
    @Test("Each place has its link")
    func places() throws {
        for link in GameLink.allCases { #expect(GameLink(link.url) == link) }
        #expect(GameLink(try #require(URL(string: "CONCLUDE://Disparus"))) == .search)
        #expect(GameLink(try #require(URL(string: "conclude://disparus/?from=event"))) == .search)
    }

    @Test("Anything else only opens the game")
    func unknown() throws {
        for text in ["conclude://", "conclude://case_001", "https://disparus", "autre://disparus"] {
            #expect(GameLink(try #require(URL(string: text))) == nil)
        }
    }
}
