import Foundation
import CaseEngine

/// The cases shipped with the game (JSON in `Resources/Cases`) and the rules (`Resources/Rules`).
/// To add a case: drop a new `case_XXX.json` in Resources/Cases and run the tests / CaseLint.
///
/// French is the source. `CasesEn` and `DailyEn` are written by `scripts/translate.py build` from the
/// French files and the tables of `scripts/translate/en`: never edit them by hand.
public enum CaseLibrary {
    public static var casesDirectory: URL { casesDirectory() }

    public static func casesDirectory(english: Bool = false) -> URL {
        Bundle.module.url(forResource: english ? "CasesEn" : "Cases", withExtension: nil)!
    }

    public static var rulesURL: URL {
        Bundle.module.url(forResource: "Rules", withExtension: nil)!.appendingPathComponent("rules.json")
    }

    public static func loadCases(english: Bool = false) throws -> [CaseFile] {
        try CaseLoader.loadCases(in: casesDirectory(english: english))
    }

    public static func loadRules() throws -> GameRules {
        guard let data = try? Data(contentsOf: rulesURL) else { throw CaseLoadError.missingFile("rules.json") }
        return try CaseLoader.loadRules(data)
    }

    /// « L'affaire du jour »: the challenges (`Resources/Daily`, see scripts/daily/gen_daily.py).
    public static func loadDaily(english: Bool = false) throws -> DailyCatalog {
        let url = Bundle.module.url(forResource: english ? "DailyEn" : "Daily", withExtension: nil)?.appendingPathComponent("daily.json")
        guard let url, let data = try? Data(contentsOf: url) else { throw CaseLoadError.missingFile("daily.json") }
        return try JSONDecoder().decode(DailyCatalog.self, from: data)
    }

    /// « Avis de recherche »: the levels (`Resources/Search`, see scripts/search/gen_search.py).
    public static func loadSearch(english: Bool = false) throws -> SearchCatalog {
        let url = Bundle.module.url(forResource: english ? "SearchEn" : "Search", withExtension: nil)?.appendingPathComponent("search.json")
        guard let url, let data = try? Data(contentsOf: url) else { throw CaseLoadError.missingFile("search.json") }
        return try JSONDecoder().decode(SearchCatalog.self, from: data)
    }
}
