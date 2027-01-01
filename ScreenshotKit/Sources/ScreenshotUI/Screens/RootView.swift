#if os(iOS)
import StoreKit
import SwiftUI
import CaseEngine
import CaseLibrary
import StoryEngine

/// Launch (01): the launch screen does the real start-up work, then fades into the game.
public struct RootView: View {
    @State private var loader = LaunchLoader()
    @State private var boot: BootData?

    public init() {}

    public var body: some View {
        ZStack {
            Trace.Colors.bg.ignoresSafeArea()
            if let boot {
                GameRoot(boot: boot, onRetry: retryLoading)
                    .transition(.opacity)
            } else {
                LoadingScreen(loader: loader) { data in
                    withAnimation(.easeInOut(duration: 0.35)) { boot = data }
                }
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { UITestHooks.shrinkWindow() }
        // An event of the App Store: the same way in as a touched reminder.
        .onOpenURL { url in
            guard let link = GameLink(url) else { return }
            ReminderInbox.shared.caseID = switch link {
            case .search: Reminders.searchID
            case .daily: Reminders.dailyID
            }
        }
    }

    /// « Réessayer » on the loading error card: the launch work runs again (saves are untouched).
    private func retryLoading() {
        loader = LaunchLoader()
        withAnimation(.easeInOut(duration: 0.2)) { boot = nil }
    }
}

/// The game's flow (UX V3 §4, §7).
///
/// Every launch, the first one included: the Bureau, with every mode open (#001 on the desk for a new
/// player, « Reprendre » when an investigation is in progress). After the first report: Qui enquête ? →
/// Affectation (12) → Bureau. In a case:
/// Dossier → ouverture → Téléphone ⇄ Carnet → Conclusion → Vérification + Rapport → Bureau.
struct GameRoot: View {
    enum Stage {
        /// Who investigates (once): after the first case, then the assignment.
        case whoInvestigates(solved: Bool)
        /// 01 · the Bureau: the modes' segmented control (Enquêtes · Alibi · Histoire).
        case home
        /// « L'affaire du jour »: a one-minute challenge, from its card on the Bureau.
        case daily(DailyToday)
        /// « Avis de recherche »: one missing person, or « Alerte express ».
        case search(SearchLevel)
        case express
        /// HISTOIRE (hub, creator, scenes, chapter results, office…).
        case story
        /// A story case's briefing (its own save slot; back to the story).
        case storyIntro(CaseFile)
        case cases
        case archive
        case profile
        case settings
        /// 02 · the case file.
        case intro(CaseFile)
        /// ALIBI: one check's mini-file (the list is the Bureau's Alibi segment).
        case alibiIntro(CaseFile)
        /// From the case file to the phone: black screen, one notification (3 s at most).
        case opening(GameSession)
        case playing(GameSession)
        /// Verification, then the closing report.
        case result(Play)
        /// 12 · official assignment to the BEN (once, after the first case).
        case assignment(solved: Bool)
        /// Every investigation solved (once): thanks, share, App Store review.
        case thanks
        /// « Voir le rapport » of a played case.
        case archived(CaseFile, Attempt)
    }

    /// A new case asked for while another one is in progress (« Commencer quand même ? »).
    struct PendingStart: Identifiable {
        let file: CaseFile
        let challenge: Challenge
        /// Number of the case whose investigation would be abandoned.
        let inProgress: Int

        var id: String { file.id }
    }

    /// A finished investigation on its way through the result screens.
    struct Play {
        let session: GameSession
        let verdict: Verdict
        let attemptID: UUID
        var revealed = false
        /// Played in « Temps détendu ».
        var relaxed = false
    }

    @State private var stage: Stage = .home
    /// Where the settings return to.
    @State private var settingsReturn: Stage = .profile
    /// Where « Voir le rapport » returns to.
    @State private var archivedReturn: DeskTab = .bureau
    @State private var attempts: [Attempt] = []
    /// The investigation the player left, if any ("Reprendre l'enquête").
    @State private var savedGame: SavedInvestigation?
    @State private var identity: PlayerIdentity = PlayerStore.identity
    @State private var assigned: Bool = PlayerStore.isAssigned
    /// « Classer quand même » was chosen on a report before the assignment.
    @State private var filedAnyway = false
    /// Starting a case while another one is in progress: asked first.
    @State private var replaceAsk: PendingStart?
    /// « Commencer quand même »: the case starts once the sheet has gone.
    @State private var replaceConfirmed: PendingStart?
    /// The case just classified as solved: its CaseCard shows on the Bureau and the RÉSOLU stamp
    /// falls on it (§6-12). Cleared once the player leaves the Bureau.
    @State private var justFiled: String?
    /// The Bureau's mode segment, remembered (§6-01).
    @AppStorage(Preferences.deskModeKey) private var deskMode: DeskMode = .investigations
    /// Today's challenge (nil if its file cannot be read: the card is simply not there).
    @State private var daily: DailyToday?
    @State private var missedDaily: [DailyToday] = []
    @Environment(\.scenePhase) private var scenePhase
    /// The story mode (its own save).
    @State private var story = StoryCoordinator()
    @AppStorage(Preferences.reduceMotionKey) private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.requestReview) private var requestReview
    /// An investigation was just solved: Apple's review request waits for the Bureau.
    @State private var reviewOwed = false
    /// « Quoi de neuf », once after an update, then from the Bureau.
    @State private var showsNews = false
    /// Rank, streak, distinctions, objectives: every mode together.
    @State private var career: Career
    @State private var distinctions: [Distinction: Date] = [:]
    /// Just earned: shown on the Bureau until it is left.
    @State private var earned: (rank: String?, distinctions: [Distinction]) = (nil, [])
    @State private var search = SearchStore.load()
    /// The page that explains the reminders.
    @State private var offer: OfferedPage?

    struct OfferedPage: Identifiable {
        let page: ReminderOffer.Page
        var id: Int { page == .ask ? 0 : 1 }
    }
    private let cases: [CaseFile]
    private let rules: GameRules?
    private let loadError: String?
    private let onRetry: () -> Void

    /// Everything was loaded by the launch screen (`LaunchLoader`): fonts, saves, rules, cases.
    init(boot: BootData, onRetry: @escaping () -> Void = {}) {
        _attempts = State(initialValue: boot.attempts)
        _savedGame = State(initialValue: boot.savedGame)
        cases = boot.cases
        rules = boot.rules
        loadError = boot.loadError
        self.onRetry = onRetry
        _career = State(initialValue: CareerStore.career(cases: boot.cases))
        let inProgress = boot.savedGame.map { saved in boot.cases.contains { $0.id == saved.snapshot.caseID } } ?? false
        let mainIDs = Set(boot.cases.filter(\.isMainInvestigation).map(\.id))
        var first = Stage.home
        if !inProgress, PlayerStore.assignmentDue(attempts: boot.attempts, caseIDs: mainIDs, filedAnyway: false) {
            // A first case was concluded but the game was left before its report was filed: screen 12 is owed.
            let solved = boot.attempts.contains { mainIDs.contains($0.caseID) && $0.solved }
            first = PlayerStore.hasChosen ? .assignment(solved: solved) : .whoInvestigates(solved: solved)
        }
        _stage = State(initialValue: first)
    }

    private var noMotion: Bool { reduceMotion || systemReduceMotion }

    var body: some View {
        ZStack {
            Trace.Colors.bg.ignoresSafeArea()
            content
        }
        .preferredColorScheme(.dark)
        .onAppear {
            refreshDaily()
            refreshCareer()
        }
        .onChange(of: scenePhase) { _, phase in
            // Back after midnight: a new day.
            if phase == .active {
                refreshDaily()
                Task { await StoreVersion.shared.refresh() }
            }
        }
        .task {
            await showNewsIfDue()
            await StoreVersion.shared.refresh()
        }
        .sheet(isPresented: $showsNews) {
            WhatsNewView(cases: mainCases, onClose: { showsNews = false })
                // Noted once the page is really there: a page iOS did not show comes back at the next launch.
                .onAppear { UserDefaults.standard.set(StoreVersion.installed, forKey: Preferences.newsSeenKey) }
                .presentationDetents([.large])
                .presentationCornerRadius(Trace.Radius.sheet)
                .presentationBackground(Trace.Colors.paper)
        }
        .sheet(item: $offer) { offered in
            RemindersPage(page: offered.page, onAccept: {
                offer = nil
                Task { await Reminders.accept(offered.page) }
            }, onClose: { offer = nil })
                .presentationDetents([.large])
                .presentationCornerRadius(Trace.Radius.sheet)
                .presentationBackground(Trace.Colors.paper)
        }
        .animation(noMotion ? .easeInOut(duration: 0.2) : Trace.Motion.paper, value: stageKey)
        .onChange(of: stageKey) { _, key in
            // The stamp belongs to the return to the Bureau (through the assignment, once).
            if key != "home" && key != "assignment" && key != "who" && key != "thanks" {
                justFiled = nil
                earned = (nil, [])
            }
        }
        .task(id: stageKey) {
            // The Bureau is there first; then the game explains its reminders, once something was finished, and
            // never on top of Apple's review request or of « Quoi de neuf ».
            guard stageKey == "home", UITestHooks.asksForReminders, !reviewOwed else { return }
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled, !showsNews, offer == nil,
                  let page = await Reminders.offer(finished: career.events.count), !Task.isCancelled, !showsNews else { return }
            Reminders.noteOffer()
            offer = OfferedPage(page: page)
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            switch phase {
            case .active:
                Reminders.clear()
                CareerStore.noteOpening()
            case .background: writeReminders()
            default: break
            }
        }
        .onChange(of: ReminderInbox.shared.caseID, initial: true) { openReminder() }
        .sheet(item: $replaceAsk, onDismiss: {
            guard let pending = replaceConfirmed else { return }
            replaceConfirmed = nil
            begin(pending.file, challenge: pending.challenge)
        }) { pending in
            PaperConfirmSheet(title: L10n.t("start.replaceTitle"),
                              message: L10n.f("start.replaceMessage", shownNumber(pending.inProgress)),
                              confirm: L10n.t("start.replaceConfirm"),
                              confirmID: "start.confirmReplace",
                              destructive: true,
                              cancel: L10n.t("start.replaceCancel"),
                              cancelID: "start.cancelReplace",
                              onConfirm: {
                                  replaceConfirmed = pending
                                  replaceAsk = nil
                              },
                              onCancel: { replaceAsk = nil })
                .presentationDetents([.medium, .large])
                .presentationCornerRadius(Trace.Radius.sheet)
                .presentationBackground(Trace.Colors.paper)
        }
    }

    /// Once after an update, on the Bureau, for someone who already played.
    private func showNewsIfDue() async {
        guard loadError == nil, case .home = stage, UITestHooks.showsNews else { return }
        let defaults = UserDefaults.standard
        let due = WhatsNew.isDue(installed: StoreVersion.installed, news: News.version,
                                 lastSeen: defaults.string(forKey: Preferences.newsSeenKey),
                                 returning: assigned || !attempts.isEmpty || savedGame != nil)
        guard due else {
            defaults.set(StoreVersion.installed, forKey: Preferences.newsSeenKey)
            return
        }
        // The Bureau first, settled in its window: a page asked for during the launch can be dropped by iOS.
        try? await Task.sleep(for: .milliseconds(600))
        guard !Task.isCancelled, case .home = stage, offer == nil, replaceAsk == nil else { return }
        showsNews = true
    }

    private func refreshDaily() {
        daily = DailyStore.today()
        missedDaily = DailyStore.missed()
    }

    /// After anything finished: the figures, and what was just earned. Returns what is new.
    @discardableResult
    private func refreshCareer() -> (rank: Rank?, distinctions: [Distinction]) {
        guard loadError == nil else { return (nil, []) }
        search = SearchStore.load()
        let update = CareerStore.update(cases: cases)
        career = update.career
        distinctions = CareerStore.earnedDates()
        if let rank = update.rank { earned.rank = rank.title(feminine: identity.id.isFeminine) }
        earned.distinctions += update.new.filter { !earned.distinctions.contains($0) }
        return (update.rank, update.new)
    }

    /// Back from « L'affaire du jour »: a series of « L'affaire du jour » just grew.
    private func dailyClosed(_ before: Int) {
        refreshDaily()
        let new = refreshCareer()
        var moment = ReviewPrompt.Moment()
        moment.solvedCases = career.solved(.investigation)
        moment.newDistinction = !new.distinctions.isEmpty
        if career.streak > before { moment.streak = career.streak }
        reviewOwed = ReviewPrompt.isDue(moment, lastAsked: Preferences.reviewDate, now: .now)
        goHome()
    }

    /// Screens slide in (fade + 24 pt); with reduced motion, they only fade.
    private var push: AnyTransition {
        noMotion ? .opacity : .opacity.combined(with: .offset(x: 24))
    }

    @ViewBuilder
    private var content: some View {
        if let loadError {
            DamagedFileView(detail: loadError, onRetry: onRetry)
        } else {
            switch stage {
            case .whoInvestigates(let solved):
                WhoInvestigatesScreen(initial: identity,
                                      onContinue: { chosen in
                                          PlayerStore.identity = chosen
                                          identity = chosen
                                          stage = .assignment(solved: solved)
                                      })
                    .transition(push)
            case .home:
                BureauView(identity: identity,
                           mode: $deskMode,
                           assigned: assigned,
                           cases: mainCases,
                           progress: progress,
                           attempts: attempts,
                           resumable: mainResumable,
                           durations: mainDurations,
                           justFiled: justFiled,
                           alibiCases: alibiCases,
                           alibiInProgressID: resumable?.file.isAlibi == true ? resumable?.file.id : nil,
                           story: storySummary,
                           // Nothing new before the end of the first investigation.
                           daily: daily,
                           missedDaily: missedDaily,
                           onDaily: { stage = .daily($0) },
                           search: SearchStore.catalog.map { ($0, search) },
                           onSearch: { stage = .search($0) },
                           onExpress: { stage = .express },
                           career: career,
                           earned: earned,
                           distinctionCount: distinctions.count,
                           onNews: { showsNews = true },
                           update: StoreVersion.shared.offered,
                           onOpen: { stage = .intro($0) },
                           onResume: resumeSaved,
                           onReport: openReport,
                           onAlibi: { stage = .alibiIntro($0) },
                           onStory: openStory,
                           onStoryVisible: {
                               story.load()
                               refreshStory()
                           },
                           onProfile: { selectTab(.investigator) },
                           onTab: selectTab)
                    .transition(.opacity)
            case .daily(let today):
                DailyView(today: today, onClose: { dailyClosed(career.streak) })
                    .transition(push)
            case .search(let level):
                SearchView(level: level, number: SearchStore.number(of: level),
                           saved: search.current.flatMap { $0.levelID == level.id && !$0.isOver ? $0 : nil },
                           next: { progress in SearchStore.catalog.flatMap { progress.next(in: $0) } },
                           onNext: { next in
                               refreshCareer()
                               stage = .search(next)
                           },
                           onClose: leaveSearch)
                    .id(level.id)
                    .transition(push)
            case .express:
                ExpressView(onClose: leaveSearch)
                    .transition(push)
            case .story:
                StoryRootView(story: story, caseInfo: storyCaseInfo, report: solvedReport, onExit: {
                    deskMode = .story
                    goHome()
                })
                .transition(.opacity)
            case .storyIntro(let file):
                DossierView(caseFile: file,
                            rules: rules,
                            durations: durations(of: file),
                            unlocked: [.calm, .investigator, .detective],
                            levels: [:],
                            saved: nil,
                            attempts: [],
                            archiveOpen: false,
                            onStart: { beginStory(file, challenge: $0) },
                            onResume: {},
                            onClose: {
                                story.leftBriefing()
                                stage = .story
                            },
                            backTitle: L10n.t("desk.mode.story"),
                            offered: [.calm, .investigator, .detective])
                    .environment(\.caseNumber, file.number)
                    .transition(push)
            case .alibiIntro(let file):
                AlibiBriefingView(caseFile: file,
                                  durations: durations(of: file),
                                  inProgress: resumable?.file.id == file.id,
                                  onStart: { start(file, challenge: $0) },
                                  onResume: resumeSaved,
                                  onClose: {
                                      deskMode = .alibi
                                      goHome()
                                  })
                    .environment(\.caseNumber, file.number)
                    .transition(push)
            case .cases, .archive:
                ArchivesView(cases: mainCases, progress: progress, attempts: attempts, savedCaseID: resumable?.file.id,
                             onOpen: { stage = .intro($0) }, onTab: selectTab)
                    .transition(.opacity)
            case .profile:
                InvestigatorView(attempts: attempts, cases: mainCases, identity: identity, assigned: assigned,
                                 onChangeIdentity: { chosen in
                                     PlayerStore.identity = chosen
                                     identity = chosen
                                 },
                                 career: career, distinctions: distinctions, search: search, alibis: alibiCases,
                                 onSettings: { openSettings(from: .profile) },
                                 onTab: selectTab)
                    .transition(.opacity)
            case .settings:
                GameSettingsView(cases: mainCases, onBack: { stage = settingsReturn })
                    .transition(push)
            case .intro(let file):
                DossierView(caseFile: file,
                            rules: rules,
                            durations: durations(of: file),
                            unlocked: unlockedLevels(of: file),
                            levels: ProgressStore.levels(of: file.id, in: attempts),
                            saved: resumable?.file.id == file.id ? resumable?.saved : nil,
                            attempts: attempts.filter { $0.caseID == file.id },
                            archiveOpen: progress[file.id]?.archiveOpen == true,
                            onStart: { start(file, challenge: $0) },
                            onResume: resumeSaved,
                            onClose: leaveBriefing)
                    .environment(\.caseNumber, file.number)
                    .transition(push)
            case .opening(let session):
                CaseOpeningView(session: session, onDone: { handOver(session) })
                    .environment(\.caseNumber, session.caseFile.number)
                    .transition(.opacity)
            case .playing(let session):
                PlayingView(session: session, onQuit: { quit(session) })
                    .environment(\.caseNumber, session.caseFile.number)
                    .transition(.opacity)
            case .result(let play) where play.session.caseFile.isAlibi:
                AlibiResultView(verdict: play.verdict, caseFile: play.session.caseFile, revealed: play.revealed,
                                level: play.session.game.challenge,
                                onFile: { fileAway(play, anyway: false) },
                                onRetry: { retry(play) },
                                onReveal: { reveal(play) })
                    .id(play.revealed)
                    .environment(\.caseNumber, play.session.caseFile.number)
                    .transition(.opacity)
            case .result(let play):
                ResultView(verdict: play.verdict, caseFile: play.session.caseFile, names: names(play.session),
                           revealed: play.revealed,
                           relaxed: play.relaxed,
                           level: play.session.game.challenge,
                           culprit: contact(play.session, play.verdict.culprit),
                           accused: contact(play.session, play.verdict.accused),
                           onFile: { fileAway(play, anyway: false) },
                           onRetry: { retry(play) },
                           onFileAnyway: { fileAway(play, anyway: true) },
                           onRevealRequested: { reveal(play) },
                           connections: play.session.game.connections.count)
                    .id(play.revealed)
                    .environment(\.caseNumber, play.session.caseFile.number)
                    .transition(.opacity)
            case .assignment(let solved):
                AssignmentView(identity: identity, rank: rank, solved: solved,
                               remainingCases: max(0, mainCases.count - 1),
                               onDesk: {
                                   PlayerStore.isAssigned = true
                                   assigned = true
                                   goHome()
                               })
                    .transition(.opacity)
            case .thanks:
                ThanksView(solvedCases: mainCases.count, onDesk: goHome)
                    .transition(.opacity)
            case .archived(let file, let attempt):
                ArchivedCaseView(caseFile: file, attempt: attempt, onClose: { selectTab(archivedReturn) },
                                 backTitle: L10n.t(archivedReturn == .bureau ? "tab.bureau" : "tab.archives"))
                    .environment(\.caseNumber, file.number)
                    .transition(push)
            }
        }
    }

    private var progress: [String: CaseProgress] { ProgressStore.summary(of: attempts) }

    /// The investigations (main mode) and the ALIBI checks.
    private var mainCases: [CaseFile] { cases.filter(\.isMainInvestigation) }
    private var alibiCases: [CaseFile] { cases.filter(\.isAlibi) }

    /// Seconds of each main case the way the player investigates (« Temps détendu » included); none
    /// without a countdown.
    private var mainDurations: [String: Int] {
        guard Preferences.pace != .calm else { return [:] }
        return Dictionary(uniqueKeysWithValues: mainCases.map { file in
            let level = Preferences.level(among: unlockedLevels(of: file))
            return (file.id, durations(of: file)[level] ?? file.durationSeconds)
        })
    }

    private var rank: Rank { career.rank }

    private func leaveSearch() {
        deskMode = .search
        goHome()
    }

    private func selectTab(_ tab: DeskTab) {
        attempts = ProgressStore.attempts()
        savedGame = SavedInvestigationStore.load()
        refreshCareer()
        switch tab {
        case .bureau:
            refreshStory()
            stage = .home
        case .archives: stage = .cases
        case .investigator: stage = .profile
        }
    }

    private func openSettings(from origin: Stage) {
        settingsReturn = origin
        stage = .settings
    }

    private var stageKey: String {
        switch stage {
        case .whoInvestigates: "who"
        case .home: "home"
        case .daily: "daily"
        case .search(let level): "search-\(level.id)"
        case .express: "express"
        case .story: "story"
        case .storyIntro(let f): "storyIntro-\(f.id)"
        case .cases: "cases"
        case .archive: "archive"
        case .profile: "profile"
        case .settings: "settings"
        case .intro(let f): "intro-\(f.id)"
        case .alibiIntro(let f): "alibiIntro-\(f.id)"
        case .opening: "opening"
        case .playing: "playing"
        case .result(let p): "result-\(p.revealed)"
        case .assignment: "assignment"
        case .thanks: "thanks"
        case .archived(_, let a): "archived-\(a.id)"
        }
    }

    /// « ‹ Bureau » from a case file that was not started.
    private func leaveBriefing() {
        deskMode = .investigations
        goHome()
    }

    /// 01 · the Bureau, with fresh progress.
    private func goHome() {
        attempts = ProgressStore.attempts()
        savedGame = SavedInvestigationStore.load()
        refreshStory()
        refreshCareer()
        stage = .home
        askForReviewIfOwed()
    }

    // MARK: Reminders

    /// A touched reminder (or a link) opens what it speaks of, from the Bureau and its pages: never over an
    /// investigation, a report or the story.
    private func openReminder() {
        guard let caseID = ReminderInbox.shared.caseID else { return }
        ReminderInbox.shared.caseID = nil
        switch stage {
        case .home: break
        case .cases, .archive, .profile, .settings, .intro, .alibiIntro: goHome()
        default: return
        }
        if caseID == Reminders.dailyID {
            refreshDaily()
            deskMode = .daily
            if let daily { stage = .daily(daily) }
            return
        }
        if caseID == Reminders.searchID {
            deskMode = .search
            return
        }
        if caseID == Reminders.profileID {
            stage = .profile
            return
        }
        guard let file = cases.first(where: { $0.id == caseID }) else { return }
        stage = file.isAlibi ? .alibiIntro(file) : .intro(file)
    }

    /// The game is left: the phone will remind of the open investigation, or of the next case.
    private func writeReminders() {
        var current = resumableNow.map { (id: $0.caseID, left: $0.remaining) }
        if let id = current?.id, !cases.contains(where: { $0.id == id }) { current = nil }
        let next = mainCases.first { progress[$0.id] == nil } ?? mainCases.first { progress[$0.id]?.solved != true }
        refreshCareer()
        var now = ReminderPlan.Situation()
        now.paused = current?.id
        now.waiting = next?.id
        now.newCases = mainCases.filter { News.cases.contains($0.number) && progress[$0.id] == nil }.count
        now.daily = daily != nil
        now.dailyDone = career.playedDays.contains(career.today)
        now.streak = career.streak
        now.distinction = Distinction.closest(in: career)
        now.rankLeft = rank.nextThreshold.map { $0 - career.solved(.investigation) }
        now.search = SearchStore.catalog.flatMap { search.next(in: $0)?.id }
        now.weekLeft = WeeklyObjective.of(week: career.today.week)
            .filter { $0.value(in: career, week: career.today.week, calendar: .current) < $0.goal }.count
        now.hours = CareerStore.hours
        now.allowed = Set(ReminderCategory.allCases).subtracting(Preferences.mutedReminders)
        let plan = ReminderPlan.plan(left: .now, calendar: .current, situation: now)
        /// One of the lines of a subject, never the same twice in a row.
        func line(_ key: String, _ variant: Int, of count: Int) -> String { "\(key).\(((variant % count) + count) % count)" }
        Reminders.write(plan) { reminder in
            switch reminder.subject {
            case .paused(let id):
                guard let title = title(of: id) else { return nil }
                return (L10n.t("reminder.lacaze"), reminder.day > 1 ? L10n.f(line("reminder.pausedSecond", reminder.variant, of: 2), title)
                    : current?.left.map { L10n.f("reminder.paused", title, PhoneFormat.countdown($0)) }
                        ?? L10n.f("reminder.pausedCalm", title))
            case .waiting(let id):
                guard let title = title(of: id) else { return nil }
                return (L10n.t(line("reminder.waiting.title", reminder.variant, of: 3)), L10n.f(line("reminder.waiting", reminder.variant, of: 3), title))
            case .daily:
                guard let title = DailyStore.today(reminder.date)?.challenge.title else { return nil }
                return (L10n.t("reminder.dailyTitle"), L10n.f(line("reminder.daily", reminder.variant, of: 4), title))
            case .streak(let days):
                let moment = reminder.day == 0 ? "tonight" : "next"
                return (L10n.f("reminder.streak.title", days), L10n.t(line("reminder.streak." + moment, reminder.variant, of: 2)))
            case .news(let count):
                return (L10n.t("reminder.news.title"), L10n.f("reminder.news.body", count))
            case .distinction(let distinction):
                let state = distinction.progress(in: career)
                guard state.goal > 1 else { return (L10n.t("reminder.distinction.title"), distinction.title + L10n.colon + distinction.detail) }
                return (L10n.t("reminder.distinction.title"), L10n.f("reminder.distinction.body", distinction.title, state.value, state.goal))
            case .rank(let left):
                guard let next = rank.next else { return nil }
                return (L10n.t("reminder.lacaze"), L10n.f("reminder.rank.body", left, next.title(feminine: identity.id.isFeminine).capitalizedFirst))
            case .search(let id):
                guard let level = SearchStore.catalog?.levels.first(where: { $0.id == id }) else { return nil }
                return (L10n.t("reminder.search.title"), L10n.f("reminder.search.body", level.name))
            case .week(let left):
                return (L10n.t("reminder.week.title"), L10n.f("reminder.week.body", left))
            case .away:
                return (L10n.t("reminder.away.title"), L10n.t("reminder.away.\(min(1, reminder.variant))"))
            }
        }
    }

    private func title(of caseID: String) -> String? {
        cases.first { $0.id == caseID }?.title.capitalizedFirst
    }

    /// The investigation in the player's hands, or the one they paused.
    private var resumableNow: (caseID: String, remaining: Double?)? {
        if case .playing(let session) = stage, session.slot == .main, session.phase == .investigating {
            return (session.caseFile.id, session.timeLeft)
        }
        return SavedInvestigationStore.load().map { ($0.snapshot.caseID, $0.timeLeft) }
    }

    /// « Voir le rapport » on a solved CaseCard: the report of its last solved attempt.
    private func openReport(_ file: CaseFile) {
        guard let attempt = ProgressStore.reportAttempt(of: file.id, in: attempts) else {
            stage = .intro(file)
            return
        }
        archivedReturn = .bureau
        stage = .archived(file, attempt)
    }

    /// The saved investigation when it is a main-mode case (the Bureau's CaseCard).
    private var mainResumable: (saved: SavedInvestigation, file: CaseFile)? {
        resumable.flatMap { $0.file.isMainInvestigation ? $0 : nil }
    }

    /// The saved investigation and its case, when it belongs to a case of this version.
    private var resumable: (saved: SavedInvestigation, file: CaseFile)? {
        guard let savedGame, let file = cases.first(where: { $0.id == savedGame.snapshot.caseID }) else { return nil }
        return (savedGame, file)
    }

    /// "Reprendre l'enquête": back to the same screen, same time, same pieces.
    private func resumeSaved() {
        guard let rules, let resumable,
              let session = GameSession(restoring: resumable.saved, caseFile: resumable.file, rules: rules,
                                        onFinish: { finished($0) }) else {
            // A save that cannot be read again: never a dead end.
            SavedInvestigationStore.clear()
            savedGame = nil
            goHome()
            return
        }
        session.begin()
        stage = .playing(session)
    }

    private func names(_ session: GameSession) -> [SuspectID: String] {
        Dictionary(uniqueKeysWithValues: session.caseFile.suspects.map { ($0.id, session.game.name(of: $0.contact)) })
    }

    /// The contact behind a suspect (the culprit, or whoever was accused).
    private func contact(_ session: GameSession, _ id: SuspectID) -> Contact? {
        session.game.index.suspect(id).flatMap { session.game.contact($0.contact) }
    }

    /// Duration of a case at each level (« Temps détendu » included).
    private func durations(of file: CaseFile) -> [Challenge: Int] {
        var result: [Challenge: Int] = [:]
        for level in Challenge.allCases {
            let base = rules.map { file.duration(for: level, rules: $0) } ?? file.durationSeconds
            result[level] = Self.relaxed(base)
        }
        return result
    }

    private static func relaxed(_ seconds: Int) -> Int {
        Preferences.relaxedTime ? Int((Double(seconds) * Preferences.relaxedTimeFactor).rounded()) : seconds
    }

    /// Levels at which a case was already solved (ranked or not).
    private func solvedLevels(of file: CaseFile) -> Set<Challenge> {
        Set(attempts.filter { $0.caseID == file.id && $0.solved }.map(\.level))
    }

    private func unlockedLevels(of file: CaseFile) -> Set<Challenge> {
        let solved = solvedLevels(of: file)
        return Set(Challenge.allCases.filter { rules?.isUnlocked($0, solvedAt: solved) ?? true })
    }

    /// A new investigation at a challenge level (replaces any saved one). Another case in progress
    /// is never dropped silently: the player confirms first. The same case asks on its own briefing.
    private func start(_ original: CaseFile, challenge: Challenge) {
        if let resumable, resumable.file.id != original.id {
            replaceAsk = PendingStart(file: original, challenge: challenge, inProgress: resumable.file.number)
            return
        }
        begin(original, challenge: challenge)
    }

    private func begin(_ original: CaseFile, challenge: Challenge) {
        guard let session = makeSession(original, challenge: challenge) else { return }
        SavedInvestigationStore.clear()
        savedGame = nil
        // The clock starts when the phone is in the player's hands.
        stage = .opening(session)
    }

    private func makeSession(_ original: CaseFile, challenge: Challenge, slot: SaveSlot = .main) -> GameSession? {
        guard let rules else { return nil }
        var played = original.configured(for: challenge, rules: rules)
        played.durationSeconds = Self.relaxed(played.durationSeconds)
        played = UITestHooks.adjusted(played)
        return GameSession(caseFile: played, rules: rules, challenge: challenge, slot: slot) { finished($0) }
    }

    // MARK: Story

    /// The Histoire card's button: the creator the first time, the hub after.
    private func openStory() {
        story.load()
        refreshStory()
        story.onStartCase = { startStoryCase($0) }
        if isPhoneScreen(story.screen) { story.screen = .hub }
        stage = .story
    }

    private func isPhoneScreen(_ screen: StoryScreen) -> Bool {
        if case .phone = screen { return true }
        return false
    }

    /// The career counts every investigation solved in ENQUÊTES.
    private func refreshStory() {
        let solved = Set(attempts.filter(\.solved).map(\.caseID)).intersection(Set(mainCases.map(\.id)))
        story.updateExternalSolved(solved)
    }

    /// h15 [OUVRIR LE DOSSIER]: the briefing, or straight back to the phone left in the story.
    private func startStoryCase(_ caseID: String) {
        guard let rules, let file = cases.first(where: { $0.id == caseID }) else {
            story.leftPhone()
            return
        }
        if let saved = SavedInvestigationStore.load(.story), saved.snapshot.caseID == caseID,
           let session = GameSession(restoring: saved, caseFile: file, rules: rules, slot: .story, onFinish: { finished($0) }) {
            session.begin()
            stage = .playing(session)
            return
        }
        stage = .storyIntro(file)
    }

    private func beginStory(_ file: CaseFile, challenge: Challenge) {
        guard let session = makeSession(file, challenge: challenge, slot: .story) else { return }
        SavedInvestigationStore.clear(.story)
        stage = .opening(session)
    }

    /// The report of a case already solved (in ENQUÊTES, or here but not filed before the game was
    /// left): the story can take it as it is.
    private func solvedReport(_ caseID: String) -> Attempt? {
        if let unfiled = StoryPreferences.unfiled, unfiled.caseID == caseID { return unfiled }
        guard mainCases.contains(where: { $0.id == caseID }) else { return nil }
        return attempts.last { $0.caseID == caseID && $0.solved }
    }

    /// « N° 001 » for an ENQUÊTES case played in a chapter, « N° C02-A » for a case of the story.
    private func storyCaseInfo(_ caseID: String) -> (title: String, label: String, chapter: Int)? {
        guard let file = cases.first(where: { $0.id == caseID }) else { return nil }
        let chapters = story.content?.campaign.chapters ?? []
        let chapter = chapters.first { $0.steps.contains { $0.caseID == caseID } }
        let number = chapter?.number ?? 1
        let letterIndex = chapter.map { c in c.steps.filter { $0.kind == .investigation }.firstIndex { $0.caseID == caseID } ?? 0 } ?? 0
        let letter = String(UnicodeScalar(UInt8(65 + min(letterIndex, 25))))
        let label = file.isStory ? "N° C\(dossierNumber(number).suffix(2))-\(letter)" : "N° \(shownNumber(file.number))"
        return (file.title, label, number)
    }

    /// « PREMIÈRE AFFECTATION » → « Première affectation ».
    static func sentenceCase(_ title: String) -> String {
        let lower = title.lowercased()
        return lower.prefix(1).uppercased() + lower.dropFirst()
    }

    /// The Bureau's Histoire card: the chapter in progress and its progress.
    private var storySummary: StoryDeskSummary {
        let chapter = story.currentChapter
        let scenes = story.sceneProgress
        return StoryDeskSummary(hasInvestigator: story.hasInvestigator,
                                chapterLine: chapter.map { L10n.f("mode.story.chapter", $0.number, Self.sentenceCase($0.title)) },
                                progress: scenes.total > 0 ? Double(max(0, scenes.index - 1)) / Double(scenes.total) : 0)
    }

    /// End of the opening: the phone just unlocked is the one the player now holds.
    private func handOver(_ session: GameSession) {
        session.begin()
        stage = .playing(session)
    }

    /// Leaving the phone (« ‹ Dossier » in the investigation bar, then « Mettre en pause »): the
    /// investigation is saved and the player is back on its case file, which offers « Reprendre
    /// l'enquête · mm:ss » (UX V3 §4); « ‹ Bureau » from there. A story case goes back to the story.
    private func quit(_ session: GameSession) {
        session.pause()
        if session.slot == .story {
            story.leftPhone()
            stage = .story
            return
        }
        deskMode = session.caseFile.isAlibi ? .alibi : .investigations
        attempts = ProgressStore.attempts()
        savedGame = SavedInvestigationStore.load()
        guard let file = cases.first(where: { $0.id == session.caseFile.id }) else { return goHome() }
        stage = file.isAlibi ? .alibiIntro(file) : .intro(file)
    }

    private func finished(_ verdict: Verdict) {
        guard case .playing(let session) = stage else { return }
        if session.slot == .story, !session.caseFile.isMainInvestigation, !session.caseFile.isAlibi {
            // A case of the story only: its result belongs to the story's save (once its report is filed).
            if verdict.isCorrect {
                StoryPreferences.unfiled = Attempt(caseID: session.caseFile.id, date: .now, score: verdict.score, solved: true,
                                                   ranked: true, found: verdict.foundCount, total: verdict.totalCount,
                                                   hintsUsed: verdict.hintsUsed, challenge: session.game.challenge,
                                                   timeUsed: verdict.elapsedSeconds)
            }
            stage = .result(Play(session: session, verdict: verdict, attemptID: UUID()))
            return
        }
        let attempt = Attempt(caseID: session.caseFile.id, date: .now, score: verdict.score, solved: verdict.isCorrect,
                              ranked: true, found: verdict.foundCount, total: verdict.totalCount,
                              hintsUsed: verdict.hintsUsed, challenge: session.game.challenge,
                              timeUsed: verdict.elapsedSeconds,
                              confrontation: verdict.confrontation)
        ProgressStore.record(attempt)
        attempts = ProgressStore.attempts()
        savedGame = nil
        // The tutorial belongs to the first play of #001 only, even if some bubbles never showed.
        if session.caseFile.number == 1 { TutorialCoach.markSeen() }
        // « Temps détendu » is read from the duration the case was played with (the setting may
        // have changed while it was paused).
        let original = cases.first { $0.id == session.caseFile.id }
        let normal = original.flatMap { file in rules.map { file.duration(for: session.game.challenge, rules: $0) } }
        let relaxed = session.isTimed && session.caseFile.durationSeconds > (normal ?? session.caseFile.durationSeconds)
        stage = .result(Play(session: session, verdict: verdict, attemptID: attempt.id, relaxed: relaxed))
    }

    /// [Classer le dossier] / « Classer quand même »: the assignment (once, after the first case), then the
    /// Bureau — where a solved case's card receives the RÉSOLU stamp.
    private func fileAway(_ play: Play, anyway: Bool) {
        reviewOwed = false
        if play.session.slot == .story {
            // T-SIG-2: back to the BEN.
            let file = play.session.caseFile
            attempts = ProgressStore.attempts()
            refreshStory()
            story.caseFinished(file.id, solved: play.verdict.isCorrect, score: play.verdict.score,
                               found: play.verdict.foundCount, total: play.verdict.totalCount,
                               seconds: play.verdict.elapsedSeconds, alibi: file.isAlibi)
            stage = .story
            return
        }
        if play.session.caseFile.isAlibi {
            deskMode = .alibi
            goHome()
            return
        }
        if anyway { filedAnyway = true }
        attempts = ProgressStore.attempts()
        deskMode = .investigations
        justFiled = play.verdict.isCorrect ? play.session.caseFile.id : nil
        let thanksDue = GameCompletion.thanksDue(
            cases: Set(mainCases.map(\.id)), solved: Set(attempts.filter(\.solved).map(\.caseID)),
            justSolved: justFiled, alreadyShown: UserDefaults.standard.bool(forKey: Preferences.thanksShownKey))
        if thanksDue {
            // The screen has its own review button: no system request on top of it.
            UserDefaults.standard.set(true, forKey: Preferences.thanksShownKey)
            stage = .thanks
            return
        }
        let new = refreshCareer()
        var moment = ReviewPrompt.Moment()
        moment.solvedCases = career.solved(.investigation)
        moment.justSolved = play.verdict.isCorrect
        moment.mark = play.revealed ? nil : play.verdict.score
        moment.newRank = new.rank != nil
        moment.newDistinction = !new.distinctions.isEmpty
        reviewOwed = ReviewPrompt.isDue(moment, lastAsked: Preferences.reviewDate, now: .now)
        if PlayerStore.assignmentDue(attempts: attempts, caseIDs: Set(mainCases.map(\.id)), filedAnyway: filedAnyway) {
            let solved = play.verdict.isCorrect
            stage = PlayerStore.hasChosen ? .assignment(solved: solved) : .whoInvestigates(solved: solved)
        } else {
            goHome()
        }
    }

    /// Apple's review request, after something went really well (`ReviewPrompt`), when the Bureau has settled. The
    /// first case solved goes through « Qui enquête ? » and the assignment: the request waits for the Bureau.
    private func askForReviewIfOwed() {
        guard reviewOwed, UITestHooks.asksForReview else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            guard case .home = stage, reviewOwed else { return }
            reviewOwed = false
            Preferences.reviewDate = .now
            requestReview()
        }
    }

    /// [REPRENDRE L'ENQUÊTE] after a wrong conclusion: the same case, the timer full again, and the
    /// pieces already filed kept (with their links).
    private func retry(_ play: Play) {
        let original = cases.first { $0.id == play.session.caseFile.id } ?? play.session.caseFile
        guard let session = makeSession(original, challenge: play.session.game.challenge, slot: play.session.slot) else { return }
        let entries = play.session.game.notebook
        session.begin()
        session.restoreNotebook(entries, seen: play.session.game.seen)
        session.restoreRelative(from: play.session.game)
        stage = .playing(session)
    }

    /// « Consulter la solution » after a wrong answer: the attempt becomes unranked.
    private func reveal(_ play: Play) {
        ProgressStore.markRevealed(play.attemptID)
        attempts = ProgressStore.attempts()
        var revealed = play
        revealed.revealed = true
        stage = .result(revealed)
    }
}

/// The case files could not be read (§6-13 « Erreur de chargement »): never a blank screen — an
/// error card with [Réessayer].
struct DamagedFileView: View {
    let detail: String
    var onRetry: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PostItNote(title: L10n.t("error.damaged"),
                       message: L10n.t("error.damagedBody"),
                       action: L10n.t("error.retry"),
                       actionID: "error.retry",
                       onAction: onRetry)
                .overlay(RoundedRectangle(cornerRadius: Trace.Radius.card, style: .continuous)
                    .strokeBorder(Trace.Colors.critical, lineWidth: 1))
            #if DEBUG
            Text(detail)
                .font(Trace.Fonts.monoSmall)
                .foregroundStyle(Trace.Colors.text3)
                .frame(maxWidth: 340, alignment: .leading)
            #endif
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DeskBackdrop())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("error.damaged")
    }
}

/// Launch arguments used by the UI tests (Debug builds only; ignored in Release):
/// `-UITestReset YES` clears the saved attempts and the investigation in progress,
/// `-UITestDuration <seconds>` shortens every case,
/// `-UITestSolved <ids>` starts with these cases already solved (comma-separated),
/// `-UITestFirstLaunch skip|show`: `skip` = a returning, assigned player (Élise A, tutorial seen);
/// `show` = a brand-new player (tutorial bubbles, who investigates after the first case),
/// `-UITestSearches <n>` starts with the first n missing persons found,
/// `-UITestNews YES` lets « Quoi de neuf » appear, `-UITestStoreVersion <number>` plays the App Store's answer,
/// `-UITestReminders YES` lets the page about reminders and iOS' question appear. The
/// reset also clears the story's save and the Bureau's remembered mode, and makes the story's lines
/// appear at once.
@MainActor
enum UITestHooks {
    /// The app was started by the UI tests (no system alert over the screens).
    static var isTesting: Bool {
        #if DEBUG
        ["UITestReset", "UITestReminders"].contains { UserDefaults.standard.object(forKey: $0) != nil }
        #else
        false
        #endif
    }

    /// iOS' question about reminders: not over the screens of the UI tests, unless they look for it.
    static var asksForReminders: Bool {
        !isTesting || UserDefaults.standard.bool(forKey: "UITestReminders")
    }

    /// Apple's review request: same rule, `-UITestReview YES` lets it appear.
    static var asksForReview: Bool {
        !isTesting || UserDefaults.standard.bool(forKey: "UITestReview")
    }

    /// « Quoi de neuf »: same rule, `-UITestNews YES` lets it appear.
    static var showsNews: Bool {
        !isTesting || UserDefaults.standard.bool(forKey: "UITestNews")
    }

    /// `-UITestStoreVersion <number>`: the App Store's version, without asking Apple.
    static var storeVersion: String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: "UITestStoreVersion")
        #else
        nil
        #endif
    }

    /// `-UITestWindow 320x690`: the game in the space of a zoomed display, on a simulator that cannot zoom.
    static func shrinkWindow() {
        #if DEBUG
        let size = (UserDefaults.standard.string(forKey: "UITestWindow") ?? "").split(separator: "x").compactMap { Double($0) }
        guard size.count == 2 else { return }
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.frame = CGRect(x: 0, y: 0, width: size[0], height: size[1]) }
        }
        #endif
    }

    static func applyAtLaunch() {
        #if DEBUG
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "UITestReset") {
            ProgressStore.reset()
            SavedInvestigationStore.clear()
            StorySaveStore.clear()
            StoryPreferences.reset()
            // Lines appear at once in the tests (the typewriter is tested by its own timing).
            StoryPreferences.textSpeed = .instant
            defaults.removeObject(forKey: Preferences.relaxedTimeKey)
            defaults.removeObject(forKey: Preferences.paceKey)
            defaults.removeObject(forKey: Preferences.briefingsKey)
            defaults.removeObject(forKey: Preferences.reduceMotionKey)
            defaults.removeObject(forKey: Preferences.deskModeKey)
            defaults.removeObject(forKey: Preferences.thanksShownKey)
            defaults.removeObject(forKey: Preferences.reviewAskedKey)
            defaults.removeObject(forKey: Preferences.newsSeenKey)
            DailyStore.reset()
            SearchStore.reset()
            CareerStore.reset()
            for key in [Preferences.remindersKey, Preferences.reviewDateKey, Preferences.offerCountKey, Preferences.offerDateKey,
                        Preferences.mutedRemindersKey] {
                defaults.removeObject(forKey: key)
            }
            for id in (defaults.string(forKey: "UITestSolved") ?? "").split(separator: ",") {
                ProgressStore.record(Attempt(caseID: String(id), date: .now, score: 80, solved: true, ranked: true,
                                             found: 5, total: 8, hintsUsed: 0))
            }
            if defaults.integer(forKey: "UITestSearches") > 0 {
                var progress = SearchProgress()
                for level in (SearchStore.catalog?.levels ?? []).prefix(defaults.integer(forKey: "UITestSearches")) {
                    progress.stars[level.id] = 3
                    progress.log.append(.init(level: level.id, date: .now, stars: 3))
                }
                SearchStore.save(progress)
            }
        }
        switch defaults.string(forKey: "UITestFirstLaunch") {
        case "skip":
            PlayerStore.identity = .default
            PlayerStore.isAssigned = true
            if Preferences.pace == nil { Preferences.pace = .detective }
            TutorialCoach.markSeen()
        case "show":
            PlayerStore.reset()
            TutorialCoach.replay()
        default:
            break
        }
        #endif
    }

    static func adjusted(_ file: CaseFile) -> CaseFile {
        #if DEBUG
        let seconds = UserDefaults.standard.integer(forKey: "UITestDuration")
        if seconds > 0 {
            var copy = file
            copy.durationSeconds = seconds
            return copy
        }
        #endif
        return file
    }
}

/// Phone while investigating; when the timer hits zero (or the player concludes), the conclusion.
struct PlayingView: View {
    let session: GameSession
    let onQuit: () -> Void

    var body: some View {
        if session.phase == .investigating {
            InvestigationView(session: session, onQuit: onQuit)
                .transition(.opacity)
        } else if session.caseFile.isAlibi {
            AlibiVerdictView(session: session)
                .transition(.opacity)
        } else if session.phase == .confronting {
            ConfrontationView(session: session)
                .transition(.opacity)
        } else {
            AccusationView(session: session)
                .transition(.opacity)
        }
    }
}
#endif
