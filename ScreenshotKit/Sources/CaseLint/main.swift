import Foundation
import CaseEngine
import CaseLibrary
import StoryEngine
import StoryLibrary

// CaseLint — checks every case shipped with the game.
//
//   swift run CaseLint
//
//   swift run CaseLint --en      (the English files)
//
//   swift run CaseLint --rules path/to/rules.json path/to/case_002.json …
//
// For each case: loads it, validates every reference, and checks it can be solved in time.
// With file arguments, checks those files instead of the shipped cases (to try a case before adding it).
// Exit code 1 if anything is wrong (used by CI).

let english = CommandLine.arguments.contains("--en")
var failed = false
do {
    var arguments = Array(CommandLine.arguments.dropFirst())
    arguments.removeAll { $0 == "--en" }
    var rulesPath: String?
    if let i = arguments.firstIndex(of: "--rules"), i + 1 < arguments.count {
        rulesPath = arguments[i + 1]
        arguments.removeSubrange(i...(i + 1))
    }
    let rules = try rulesPath.map { try CaseLoader.loadRules(Data(contentsOf: URL(fileURLWithPath: $0))) } ?? CaseLibrary.loadRules()
    let cases = arguments.isEmpty
        ? try CaseLibrary.loadCases(english: english)
        : try arguments.map { path in
            let url = URL(fileURLWithPath: path)
            return try CaseLoader.loadCase(Data(contentsOf: url), name: url.lastPathComponent)
        }
    print("CONCLUDE CaseLint — CaseEngine \(CaseEngine.version) — \(cases.count) case(s)\n")
    for file in cases {
        let issues = CaseValidator.validate(file)
        let report = CaseAnalysis.analyze(file, rules: rules)
        let minutes = file.durationSeconds / 60, seconds = file.durationSeconds % 60
        let label = file.isAlibi ? "ALIBI #\(String(format: "%03d", file.number - 100))" : "#\(String(format: "%03d", file.number))"
        print("\(label) \(file.title)  (\(minutes):\(String(format: "%02d", seconds)), difficulty \(file.difficulty))")
        if let claim = file.claim, let holds = file.solution.alibiHolds {
            print("  claim: \(claim.statement) → \(holds ? "CONFIRMÉ" : "CONTREDIT")")
        }
        print("  suspects: \(file.suspects.count) · evidence: \(file.evidence.count) (key \(report.keyEvidenceCount)) · hints: \(file.hints.count)")
        print("  messages: \(report.messageCount) · photos: \(report.photoCount) · noise: \(Int(report.noiseRatio * 100)) % of messages are not evidence")
        print("  minimum action cost to see all key evidence: \(report.minimumKeyCost) s · estimated solve time: \(report.estimatedSolveSeconds) s")
        if let path = file.minimalPath, let seconds = report.minimalPathSeconds {
            print("  minimal path: \(path.joined(separator: ", ")) · \(seconds) s to see the essentials")
        }
        if !report.isComfortablySolvable {
            print("  ⚠️  estimated solve time is above 75 % of the duration")
        }
        let timed = Challenge.allCases.filter(\.isTimed)
        let levels = timed.map { level -> String in
            let d = file.duration(for: level, rules: rules)
            return "\(level.rawValue) \(d / 60):\(String(format: "%02d", d % 60))"
        }
        print("  challenges: " + levels.joined(separator: " · "))
        if let shortest = timed.map({ file.duration(for: $0, rules: rules) }).min(),
           report.estimatedSolveSeconds > shortest * 3 / 4 {
            print("  ✗ not solvable at the hardest level (\(report.estimatedSolveSeconds) s for \(shortest) s)")
            failed = true
        }
        if issues.isEmpty {
            print("  ✓ valid\n")
        } else {
            failed = true
            issues.forEach { print("  ✗ \($0.message)") }
            print("")
        }
    }
} catch {
    print("Failed to load cases: \(error)")
    failed = true
}
// « L'affaire du jour » (Resources/Daily).
do {
    let daily = try CaseLibrary.loadDaily(english: english)
    let issues = DailyValidator.validate(daily)
    print("DAILY · \(daily.challenges.count) challenges")
    if issues.isEmpty { print("  ✓ valid") } else { failed = true; issues.forEach { print("  ✗ \($0)") } }
} catch {
    print("Failed to load the daily challenges: \(error)")
    failed = true
}
// The story mode (Resources/Story): valid, and a summary of what each chapter plays.
do {
    let story = try StoryLibrary.load(english: english)
    let knownCases = Set((try? CaseLibrary.loadCases())?.map(\.id) ?? [])
    let issues = StoryValidator.validate(story, knownCases: knownCases)
    print("STORY · \(story.campaign.chapters.count) chapters · \(story.scenes.count) scenes · \(story.locations.count) sets · \(story.npcs.count) people")
    for chapter in story.campaign.chapters {
        let scenes = chapter.steps.compactMap { $0.scene.flatMap(story.scene) }
        let seconds = scenes.map { scene -> Double in
            let words = scene.dialogue.map { $0.text.split(separator: " ").count }.reduce(0, +)
            return Double(words) / 2.5 + scene.beats.compactMap(\.seconds).reduce(0, +)
        }
        let cases = chapter.steps.compactMap(\.caseID)
        print("  \(String(format: "%02d", chapter.number)) \(chapter.title) (\(chapter.status.rawValue)) · \(chapter.steps.count) steps · scenes: "
              + zip(scenes, seconds).map { "\($0.id) ~\(Int($1)) s" }.joined(separator: ", ")
              + (cases.isEmpty ? "" : " · cases: " + cases.joined(separator: ", ")))
    }
    if issues.isEmpty {
        print("  ✓ story valid")
    } else {
        failed = true
        issues.forEach { print("  ✗ \($0)") }
    }
} catch {
    print("Failed to load the story: \(error)")
    failed = true
}
exit(failed ? 1 : 0)
