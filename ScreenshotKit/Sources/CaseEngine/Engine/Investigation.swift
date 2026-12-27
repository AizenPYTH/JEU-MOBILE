import Foundation

/// A notification shown by the seized phone during the investigation.
public struct PhoneNotification: Identifiable, Hashable, Sendable {
    public var id: String
    public var app: AppID
    public var title: String
    public var body: String
    /// Phone time when it arrived.
    public var at: Moment
    public var opens: ItemRef?
    public var level: LiveEvent.Level = .normal
    /// The phone it arrived on (nil: the one in hand).
    public var device: String? = nil

    public init(id: String, app: AppID, title: String, body: String, at: Moment,
                opens: ItemRef? = nil, level: LiveEvent.Level = .normal, device: String? = nil) {
        self.device = device
        self.id = id
        self.app = app
        self.title = title
        self.body = body
        self.at = at
        self.opens = opens
        self.level = level
    }
}

/// Something the UI should react to (banner, "-12 s" flash, haptics…). Drained with `drainEvents()`.
public enum InvestigationEvent: Hashable, Sendable {
    case notification(PhoneNotification)
    /// The victim's relative wrote for the first time.
    case relativeWrote
    case timeSpent(seconds: Int, action: TimedAction)
    case lowTime
    case timeUp
}

/// Actions that cost investigation time (amounts in `rules.json`).
public enum TimedAction: String, Hashable, Sendable {
    case openApp, openConversation, loadOlderMessages, search, openPhoto, analyzePhoto, openTrack,
         openCalendarEvent, openNote, openMail, openBrowserEntry, openContact, recoverMessage, unlockAttempt,
         listenVoice
}

/// Something the player pinned to the notebook ("◆ Épinglé"), optionally linked to a suspect.
public struct NotebookEntry: Codable, Hashable, Sendable, Identifiable {
    /// How the player reads an item linked to a suspect. Their own reasoning only: the engine
    /// never checks it and it does not count in the score.
    public enum Stance: String, Codable, Hashable, Sendable {
        /// "Contre lui / elle".
        case incriminates
        /// "En sa faveur".
        case clears
    }

    public var ref: ItemRef
    public var linkedTo: SuspectID?
    /// Investigation time when it was pinned.
    public var pinnedAtElapsed: Double
    /// Set by the player on a linked item (optional in saved games from earlier versions).
    public var stance: Stance? = nil

    public var id: ItemRef { ref }
}

/// A chain the player draws in the Carnet (« Connexions », UX V3 §6-09): two or more elements —
/// pieces of the file or people — and, between two neighbours, what links them. The player's own
/// reasoning: the engine never says whether a connection is right, and it does not count in the score.
public struct Connection: Codable, Hashable, Sendable, Identifiable {
    /// What links two elements.
    public enum Verb: String, Codable, CaseIterable, Hashable, Sendable {
        case contradicts, confirms, samePlace, sameTime, implicates
    }

    /// An element of a chain: a filed piece, or a person of the case.
    public enum Node: Codable, Hashable, Sendable {
        case piece(ItemRef)
        case person(SuspectID)
    }

    public var id: Int
    public var nodes: [Node]
    /// `verbs[i]` links `nodes[i]` and `nodes[i + 1]`.
    public var verbs: [Verb]
}

/// Manual marks the player can tick on a suspect's file.
public enum SuspectMark: String, Codable, CaseIterable, Hashable, Sendable {
    case nearTheScene, liedAboutAlibi, hasMotive, hasAlibi
}

public enum AppAccess: Equatable, Sendable {
    case open
    case locked
}

/// One play of a case: owns the timer and everything the player did.
///
/// Time model: `elapsed = real time while investigating + time costs of actions`.
/// Reading, searching and analysing all cost seconds, so every tap is a decision.
/// Not thread-safe by design: the UI keeps it on the main actor.
public final class Investigation {
    public enum Phase: String, Codable, Sendable {
        case briefing, investigating, accusing, confronting, finished
    }

    public let caseFile: CaseFile
    public let rules: GameRules
    public let clock: any GameClock
    public let index: CaseIndex
    /// The challenge level this play was started at (its duration is already in `caseFile`).
    public let challenge: Challenge

    public private(set) var phase: Phase = .briefing
    public private(set) var isPaused = false
    /// Real seconds spent investigating (while not paused).
    public private(set) var activeSeconds: Double = 0
    /// Seconds consumed by actions.
    public private(set) var penaltySeconds: Double = 0

    public private(set) var currentDeviceID: String
    public private(set) var seen: Set<ItemRef> = []
    public private(set) var openedApps: Set<AppID> = []
    public private(set) var unlockedApps: Set<AppID> = []
    public private(set) var recoveredMessages: Set<String> = []
    public private(set) var readConversations: Set<String> = []
    public private(set) var loadedPages: [String: Int] = [:]
    public private(set) var deliveredEvents: [LiveEvent] = []
    public private(set) var notifications: [PhoneNotification] = []
    /// The notebook, in pinning order.
    public private(set) var notebook: [NotebookEntry] = []
    public private(set) var marks: [SuspectID: Set<SuspectMark>] = [:]
    /// The player's connections, in the order they were drawn.
    public private(set) var connections: [Connection] = []
    public private(set) var usedHints: [Hint] = []
    public private(set) var searchCount = 0
    public private(set) var readNotifications: Set<String> = []
    public private(set) var verdict: Verdict?
    /// What the player answered to the victim's relative, in order.
    public private(set) var relativeAnswers: [RelativeAnswer] = []
    /// Lines of the relative's thread already on screen.
    public private(set) var relativeLinesRead = 0
    /// The suspect being faced and what was opposed to them.
    public private(set) var confrontation: ConfrontationState?
    /// « Revenir au dossier » was used (once in an investigation).
    public private(set) var hasReturnedToFile = false

    private var lastTick: Date?
    private var warnedLowTime = false
    private var announcedRelative = false
    private var pendingEvents: [InvestigationEvent] = []

    /// `caseFile` is the case as played: use `CaseFile.configured(for:rules:)` for a challenge level.
    public init(caseFile: CaseFile, rules: GameRules, clock: any GameClock, challenge: Challenge = .detective) {
        self.caseFile = caseFile
        self.rules = rules
        self.clock = clock
        self.challenge = challenge
        self.index = CaseIndex(caseFile)
        self.currentDeviceID = caseFile.devices.first?.id ?? ""
    }

    /// Resumes a saved investigation. Live events and notifications are recomputed from the saved
    /// elapsed time (same timeline as before). It comes back paused: call `resume()` once the phone
    /// is on screen. Returns nil for a snapshot of another case or version.
    public convenience init?(restoring saved: InvestigationSnapshot, caseFile: CaseFile, rules: GameRules, clock: any GameClock) {
        guard saved.schemaVersion == InvestigationSnapshot.currentSchemaVersion, saved.caseID == caseFile.id,
              saved.phase == .investigating || saved.phase == .accusing || saved.phase == .confronting,
              caseFile.devices.contains(where: { $0.id == saved.currentDeviceID }) else { return nil }
        var file = caseFile
        file.durationSeconds = saved.durationSeconds
        self.init(caseFile: file, rules: rules, clock: clock, challenge: saved.challenge ?? .detective)
        phase = saved.phase
        activeSeconds = saved.activeSeconds
        penaltySeconds = saved.penaltySeconds
        currentDeviceID = saved.currentDeviceID
        seen = saved.seen
        openedApps = saved.openedApps
        unlockedApps = saved.unlockedApps
        recoveredMessages = saved.recoveredMessages
        readConversations = saved.readConversations
        loadedPages = saved.loadedPages
        notebook = saved.notebook
        marks = saved.marks
        connections = saved.connections ?? []
        relativeAnswers = saved.relativeAnswers ?? []
        relativeLinesRead = saved.relativeLinesRead ?? 0
        confrontation = saved.confrontation
        hasReturnedToFile = saved.hasReturnedToFile ?? false
        if phase == .confronting && confrontationScript == nil { phase = .accusing; confrontation = nil }
        usedHints = saved.usedHintIDs.compactMap { id in caseFile.hints.first { $0.id == id } }
        searchCount = saved.searchCount
        deliverDueEvents()
        readNotifications = saved.readNotifications
        warnedLowTime = isLowOnTime
        announcedRelative = hasRelativeWritten
        pendingEvents.removeAll() // the player already saw these before leaving
        isPaused = true
    }

    // MARK: - Timer

    /// False in « Tranquille »: the time spent is still counted (the phone's clock, what arrives during
    /// the investigation), but nothing is ever taken from the player.
    public var isTimed: Bool { challenge.isTimed }
    public var durationSeconds: Double { Double(caseFile.durationSeconds) }
    public var elapsedSeconds: Double {
        let spent = activeSeconds + penaltySeconds
        return isTimed ? min(durationSeconds, spent) : spent
    }
    /// Without a countdown, the whole time is always left.
    public var remainingSeconds: Double {
        isTimed ? max(0, durationSeconds - activeSeconds - penaltySeconds) : durationSeconds
    }
    public var isLowOnTime: Bool { isTimed && remainingSeconds <= Double(rules.lowTimeWarningSeconds) }
    /// The phone's own clock: case start time + everything spent so far.
    /// Without a countdown it stops after half an hour, so that a long evening of reading never makes
    /// « aujourd'hui » become « hier » in the phone.
    public var phoneNow: Moment {
        let shown = isTimed ? elapsedSeconds : min(elapsedSeconds, Self.longestPhoneClock)
        return caseFile.phoneStartTime.adding(seconds: Int64(shown))
    }
    static let longestPhoneClock: Double = 1800

    /// Starts the countdown (after the briefing).
    public func start() {
        guard phase == .briefing else { return }
        phase = .investigating
        lastTick = clock.now
        deliverDueEvents()
    }

    /// Advances the timer to the clock's current time. Call it regularly (the UI does ~4×/s).
    /// A clock going backwards or a huge jump (app suspended without `pause`) never punishes the player.
    public func tick() {
        guard phase == .investigating, !isPaused else { return }
        let now = clock.now
        let delta = lastTick.map { now.timeIntervalSince($0) } ?? 0
        lastTick = now
        if delta > 0 { activeSeconds += min(delta, 2) }
        afterTimeChange()
    }

    /// Stops the countdown (app in background, system interruption).
    public func pause() {
        guard !isPaused else { return }
        tick()
        isPaused = true
    }

    public func resume() {
        guard isPaused else { return }
        isPaused = false
        lastTick = clock.now
    }

    /// Ends the investigation early: the player is ready to accuse.
    public func requestAccusation() {
        guard phase == .investigating else { return }
        tick()
        phase = .accusing
    }

    /// Back to the phone from the accusation screen — only while time remains.
    public func cancelAccusation() {
        guard phase == .accusing, remainingSeconds > 0 else { return }
        phase = .investigating
        lastTick = clock.now
    }

    public func drainEvents() -> [InvestigationEvent] {
        defer { pendingEvents.removeAll() }
        return pendingEvents
    }

    private func spend(_ action: TimedAction, seconds: Int) {
        guard isTimed, phase == .investigating, seconds > 0 else { return }
        penaltySeconds += Double(seconds)
        pendingEvents.append(.timeSpent(seconds: seconds, action: action))
        afterTimeChange()
    }

    private func afterTimeChange() {
        deliverDueEvents()
        if !announcedRelative && hasRelativeWritten {
            announcedRelative = true
            pendingEvents.append(.relativeWrote)
        }
        if isLowOnTime && !warnedLowTime && remainingSeconds > 0 {
            warnedLowTime = true
            pendingEvents.append(.lowTime)
        }
        if remainingSeconds <= 0 && phase == .investigating {
            phase = .accusing
            pendingEvents.append(.timeUp)
        }
    }

    // MARK: - Live events

    private func deliverDueEvents() {
        let done = Set(deliveredEvents.map(\.id))
        let due = caseFile.devices.flatMap(\.liveEvents)
            .filter { $0.kind != .typing && !done.contains($0.id) && Double($0.dueSeconds) <= elapsedSeconds }
            .sorted { $0.dueSeconds < $1.dueSeconds }
        for var event in due {
            let at = caseFile.phoneStartTime.adding(seconds: Int64(event.afterSeconds))
            // A live message is timestamped when it arrives.
            event.message?.at = at
            event.call?.at = at
            deliveredEvents.append(event)
            let notification = PhoneNotification(id: event.id, app: event.app, title: event.title,
                                                 body: event.body, at: at, opens: event.opens, level: event.level ?? .normal,
                                                 device: index.device(of: event.id)?.id)
            notifications.insert(notification, at: 0)
            pendingEvents.append(.notification(notification))
        }
    }

    /// What is happening right now and will leave no trace, or not yet: the phone rings, someone is
    /// writing. A time cost may jump over it: it is never needed.
    public var liveSignal: LiveEvent? {
        guard phase == .investigating else { return nil }
        return caseFile.devices.lazy.flatMap(\.liveEvents).first { event in
            guard event.kind == .typing || event.kind == .call, let lasts = event.lastsSeconds else { return false }
            return Double(event.afterSeconds) <= elapsedSeconds && elapsedSeconds < Double(event.afterSeconds + lasts)
        }
    }

    // MARK: - Phone data (what the player can see right now)

    public var device: Device { index.device(currentDeviceID) ?? caseFile.devices[0] }

    /// Switches to another seized phone (cases with several devices).
    public func selectDevice(_ id: String) {
        guard index.device(id) != nil else { return }
        currentDeviceID = id
    }

    /// Someone, as the phone in hand names them, or else as another seized phone does.
    public func contact(_ id: ContactID) -> Contact? { device.contacts.first { $0.id == id } ?? index.contact(id) }

    /// Display name of a sender: the contact's name, or the owner's.
    public func name(of id: ContactID) -> String { name(of: id, on: device) }

    /// The same, for the sender or the caller of an item: the names are those of the phone it is in.
    public func name(of id: ContactID, in ref: ItemRef) -> String { name(of: id, on: index.device(of: ref.id) ?? device) }

    private func name(of id: ContactID, on device: Device) -> String {
        if id == ownerContactID { return device.contacts.first { $0.isOwner == true }?.name ?? id }
        return (device.contacts.first { $0.id == id } ?? index.contact(id))?.name ?? id
    }

    /// « Téléphone de Théo », to tell the pieces apart when several phones were seized.
    public func phoneLabel(of ref: ItemRef) -> String? {
        caseFile.devices.count > 1 ? index.device(of: ref.id)?.label : nil
    }

    public func title(of conversation: Conversation) -> String {
        conversation.title ?? conversation.participants.map { name(of: $0) }.joined(separator: ", ")
    }

    /// Every message of a conversation the phone currently shows, oldest first
    /// (deleted ones only once recovered; live ones once arrived; sender deletions as tombstones).
    public func visibleMessages(in conversationID: String) -> [VisibleMessage] {
        guard let conversation = index.conversation(conversationID) else { return [] }
        let deletedBySender = Set(liveDeletions.keys)
        func state(_ id: String) -> VisibleMessage.State {
            deletedBySender.contains(id) ? (recoveredMessages.contains(id) ? .recovered : .removedBySender) : .normal
        }
        var result: [VisibleMessage] = []
        for message in conversation.messages {
            if message.deletedAt != nil {
                if recoveredMessages.contains(message.id) { result.append(VisibleMessage(message: message, state: .recovered)) }
                continue
            }
            result.append(VisibleMessage(message: message, state: state(message.id)))
        }
        for event in deliveredEvents where event.kind == .message && event.conversation == conversationID {
            if let message = event.message {
                result.append(VisibleMessage(message: message,
                                             state: state(message.id),
                                             isLive: true))
            }
        }
        // A voice message not heard yet says nothing: neither the list nor the search quote it.
        return result.map { visible in
            guard !isHeard(visible.message) else { return visible }
            var hidden = visible
            hidden.message.text = nil
            return hidden
        }
        .sorted { $0.message.at < $1.message.at }
    }

    /// The part of the conversation already loaded on screen (the most recent pages).
    public func loadedMessages(in conversationID: String) -> [VisibleMessage] {
        let all = visibleMessages(in: conversationID)
        // Messages arrived since come on top of the pages: they never push the oldest one out.
        let count = max(1, loadedPages[conversationID] ?? 1) * rules.messagesPageSize + all.filter(\.isLive).count
        return Array(all.suffix(count))
    }

    public func hasOlderMessages(in conversationID: String) -> Bool {
        visibleMessages(in: conversationID).count > loadedMessages(in: conversationID).count
    }

    public func unreadCount(in conversationID: String) -> Int {
        guard !readConversations.contains(conversationID) else {
            // Messages that arrived after the conversation was read.
            return deliveredEvents.filter { $0.kind == .message && $0.conversation == conversationID
                && !seen.contains(ItemRef(.message, $0.message?.id ?? "")) }.count
        }
        return visibleMessages(in: conversationID).filter { $0.message.unread == true || $0.isLive }.count
    }

    /// Conversations, most recent activity first.
    public var conversations: [ConversationSummary] {
        device.conversations.map { conversation in
            let messages = visibleMessages(in: conversation.id)
            return ConversationSummary(conversation: conversation, last: messages.last, unread: unreadCount(in: conversation.id))
        }
        .sorted { ($0.last?.message.at ?? Moment(seconds: 0)) > ($1.last?.message.at ?? Moment(seconds: 0)) }
    }

    /// Messages their sender deleted during the investigation, and when.
    private var liveDeletions: [String: Moment] {
        Dictionary(deliveredEvents.filter { $0.kind == .deletion }.compactMap { event in
            event.deletesMessage.map { ($0, caseFile.phoneStartTime.adding(seconds: Int64(event.afterSeconds))) }
        }, uniquingKeysWith: { a, _ in a })
    }

    /// "Récemment supprimés": messages deleted before the investigation, or under the player's eyes
    /// (nothing is ever lost for good).
    public var trash: [TrashItem] {
        let live = liveDeletions
        return device.conversations.flatMap { conversation in
            conversation.messages.compactMap { message -> TrashItem? in
                guard let deletedAt = message.deletedAt ?? live[message.id] else { return nil }
                return TrashItem(message: message, conversationID: conversation.id, deletedAt: deletedAt,
                                 isRecovered: recoveredMessages.contains(message.id))
            }
        }
        .sorted { $0.deletedAt > $1.deletedAt }
    }

    /// Call history, most recent first (includes calls received during the investigation).
    public var calls: [Call] {
        let live = deliveredEvents.compactMap(\.call).filter { index.device(of: $0.id)?.id == device.id }
        return (device.calls + live).sorted { $0.at > $1.at }
    }

    /// Photo library in the order of the metadata date — like a real library.
    public var photos: [Photo] { device.photos.sorted { $0.takenAt > $1.takenAt } }

    /// The notifications of the phone in hand.
    public var phoneNotifications: [PhoneNotification] { notifications.filter { ($0.device ?? device.id) == device.id } }

    public var unreadNotificationsCount: Int { phoneNotifications.filter { !readNotifications.contains($0.id) }.count }

    public func access(to app: AppID) -> AppAccess {
        let locked = device.lockedApps.contains { $0.app == app }
        return locked && !unlockedApps.contains(app) ? .locked : .open
    }

    // MARK: - Actions (they cost time)

    /// Opens an app. Returns `.locked` if it needs a code first (no time spent then).
    @discardableResult
    public func openApp(_ app: AppID) -> AppAccess {
        guard access(to: app) == .open else { return .locked }
        openedApps.insert(app)
        seen.insert(ItemRef(.app, app.rawValue))
        spend(.openApp, seconds: rules.timeCosts.openApp)
        return .open
    }

    /// Tries a code on a locked app. Every attempt costs time.
    @discardableResult
    public func unlock(_ app: AppID, code: String) -> Bool {
        spend(.unlockAttempt, seconds: rules.timeCosts.unlockAttempt)
        guard let lock = device.lockedApps.first(where: { $0.app == app }) else { return true }
        guard lock.code == code.trimmingCharacters(in: .whitespaces) else { return false }
        unlockedApps.insert(app)
        return true
    }

    public func openConversation(_ id: String) {
        guard index.conversation(id) != nil else { return }
        readConversations.insert(id)
        if loadedPages[id] == nil { loadedPages[id] = 1 }
        spend(.openConversation, seconds: rules.timeCosts.openConversation)
    }

    /// Scrolls further back in time: loads one more page of older messages.
    public func loadOlderMessages(in id: String) {
        guard hasOlderMessages(in: id) else { return }
        loadedPages[id, default: 1] += 1
        spend(.loadOlderMessages, seconds: rules.timeCosts.loadOlderMessages)
    }

    /// Makes sure a message is loaded on screen (used when jumping to it from search or a
    /// notification — the search itself already cost time).
    public func reveal(messageID: String) {
        guard let conversationID = index.conversationID(ofMessage: messageID) else { return }
        let all = visibleMessages(in: conversationID)
        guard let position = all.firstIndex(where: { $0.message.id == messageID }) else { return }
        let fromEnd = all.count - position
        let pages = (fromEnd + rules.messagesPageSize - 1) / rules.messagesPageSize
        loadedPages[conversationID] = max(loadedPages[conversationID] ?? 1, pages)
        readConversations.insert(conversationID)
    }

    /// Searches every message of the current phone. Costs time, even with no result.
    public func search(_ query: String) -> [SearchHit] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        chargeSearch()
        let pool = device.conversations.map { ($0, visibleMessages(in: $0.id)) }
        return MessageSearch.search(trimmed, in: pool, contacts: device.contacts)
    }

    /// Every search (Messages or the whole phone) costs the same time.
    func chargeSearch() {
        searchCount += 1
        spend(.search, seconds: rules.timeCosts.search)
    }

    public func openPhoto(_ id: String) {
        guard index.photo(id) != nil else { return }
        seen.insert(ItemRef(.photo, id))
        spend(.openPhoto, seconds: rules.timeCosts.openPhoto)
    }

    /// Looks closely: metadata (real date taken, place, device) and details.
    public func analyzePhoto(_ id: String) {
        guard index.photo(id) != nil, !seen.contains(ItemRef(.photoInfo, id)) else { return }
        seen.insert(ItemRef(.photoInfo, id))
        spend(.analyzePhoto, seconds: rules.timeCosts.analyzePhoto)
    }

    public func isAnalyzed(_ photoID: String) -> Bool { seen.contains(ItemRef(.photoInfo, photoID)) }

    /// Whether a place shows on the map: always, or once one of its `revealedBy` items has been
    /// seen, or once a route through it has been opened.
    public func isKnown(_ place: Place) -> Bool {
        guard let refs = place.revealedBy, !refs.isEmpty else { return true }
        if refs.contains(where: { seen.contains($0) }) { return true }
        return device.tracks.contains { track in
            seen.contains(ItemRef(.track, track.id)) && track.points.contains { $0.place == place.id }
        }
    }

    /// Places currently shown on the map.
    public var knownPlaces: [Place] { device.places.filter(isKnown) }

    public func openTrack(_ id: String) {
        guard index.track(id) != nil else { return }
        seen.insert(ItemRef(.track, id))
        spend(.openTrack, seconds: rules.timeCosts.openTrack)
    }

    public func openCalendarEvent(_ id: String) {
        seen.insert(ItemRef(.calendar, id))
        spend(.openCalendarEvent, seconds: rules.timeCosts.openCalendarEvent)
    }

    public func openNote(_ id: String) {
        seen.insert(ItemRef(.note, id))
        spend(.openNote, seconds: rules.timeCosts.openNote)
    }

    public func openMail(_ id: String) {
        seen.insert(ItemRef(.mail, id))
        spend(.openMail, seconds: rules.timeCosts.openMail)
    }

    public func openBrowserEntry(_ id: String) {
        seen.insert(ItemRef(.browser, id))
        spend(.openBrowserEntry, seconds: rules.timeCosts.openBrowserEntry)
    }

    public func openContact(_ id: ContactID) {
        seen.insert(ItemRef(.contact, id))
        spend(.openContact, seconds: rules.timeCosts.openContact)
    }

    /// Restores a deleted message from the Trash back into its conversation.
    public func recoverMessage(_ id: String) {
        guard let message = index.message(id), message.deletedAt != nil || liveDeletions[id] != nil, !recoveredMessages.contains(id) else { return }
        recoveredMessages.insert(id)
        seen.insert(ItemRef(.message, id))
        spend(.recoverMessage, seconds: rules.timeCosts.recoverMessage)
    }

    /// Listens to a voice message, or reads its transcript: costs time once.
    public func listen(to id: String) {
        guard let message = index.message(id), message.voice != nil, !isHeard(message) else { return }
        seen.insert(ItemRef(.message, id))
        spend(.listenVoice, seconds: rules.timeCosts.listenVoice)
    }

    /// The UI reports what actually appeared on screen (free): messages, calls, drafts, notifications…
    /// A voice message on screen is not heard yet: only `listen(to:)` counts.
    public func markSeen(_ ref: ItemRef) {
        if ref.kind == .message, let message = index.message(ref.id), !isHeard(message) { return }
        seen.insert(ref)
    }

    /// What was seen in a previous try of the same case (« Reprendre l'enquête »): stays seen.
    public func restoreSeen(_ refs: Set<ItemRef>) {
        seen.formUnion(refs)
    }

    // MARK: - The victim's relative (see RelativeThread)

    func record(_ answer: RelativeAnswer) { relativeAnswers.append(answer) }

    public func markRelativeRead() { relativeLinesRead = relativeThread.count }

    /// Keeps the conversation of a previous try of the same case.
    public func restoreRelative(answers: [RelativeAnswer], linesRead: Int) {
        relativeAnswers = answers
        relativeLinesRead = linesRead
    }

    public func markNotificationsRead() {
        for n in phoneNotifications { readNotifications.insert(n.id) }
    }

    // MARK: - Notebook (free: organising is not investigating)

    public func isPinned(_ ref: ItemRef) -> Bool { notebook.contains { $0.ref == ref } }

    /// Pins an item to the notebook, or removes it if already pinned. Returns the new state.
    @discardableResult
    public func togglePin(_ ref: ItemRef) -> Bool {
        if let i = notebook.firstIndex(where: { $0.ref == ref }) {
            notebook.remove(at: i)
            // A piece taken out of the file leaves the chains it was part of.
            connections.removeAll { $0.nodes.contains(.piece(ref)) }
            return false
        }
        notebook.append(NotebookEntry(ref: ref, linkedTo: nil, pinnedAtElapsed: elapsedSeconds))
        markSeen(ref)
        return true
    }

    /// Links an item to a suspect (pins it if needed); `nil` unlinks it.
    public func link(_ ref: ItemRef, to suspect: SuspectID?) {
        if let suspect, index.suspect(suspect) == nil { return }
        if let i = notebook.firstIndex(where: { $0.ref == ref }) {
            if notebook[i].linkedTo != suspect { notebook[i].stance = nil } // a new suspect, a new reading
            notebook[i].linkedTo = suspect
        } else {
            notebook.append(NotebookEntry(ref: ref, linkedTo: suspect, pinnedAtElapsed: elapsedSeconds))
            markSeen(ref)
        }
    }

    /// Records how the player reads a linked item (against / in favour of the suspect, or nil).
    /// Ignored for an item that is not linked to a suspect.
    public func setStance(_ stance: NotebookEntry.Stance?, for ref: ItemRef) {
        guard let i = notebook.firstIndex(where: { $0.ref == ref }), notebook[i].linkedTo != nil else { return }
        notebook[i].stance = stance
    }

    // MARK: - Connections (free, like the rest of the notebook)

    /// A filed piece or a person of the case.
    public func isValid(_ node: Connection.Node) -> Bool {
        switch node {
        case .piece(let ref): isPinned(ref)
        case .person(let id): index.suspect(id) != nil
        }
    }

    /// Draws a new chain of two elements. Nil if an element is not in the file or both are the same.
    @discardableResult
    public func connect(_ first: Connection.Node, _ second: Connection.Node, verb: Connection.Verb) -> Connection? {
        guard first != second, isValid(first), isValid(second) else { return nil }
        let connection = Connection(id: (connections.map(\.id).max() ?? 0) + 1, nodes: [first, second], verbs: [verb])
        connections.append(connection)
        return connection
    }

    /// « + Ajouter un élément »: extends a chain from its last element. False if the element is
    /// invalid or already in the chain.
    @discardableResult
    public func extend(_ connectionID: Int, with node: Connection.Node, verb: Connection.Verb) -> Bool {
        guard let i = connections.firstIndex(where: { $0.id == connectionID }), isValid(node),
              !connections[i].nodes.contains(node) else { return false }
        connections[i].nodes.append(node)
        connections[i].verbs.append(verb)
        return true
    }

    public func removeConnection(_ connectionID: Int) {
        connections.removeAll { $0.id == connectionID }
    }

    public func linkedEntries(for suspect: SuspectID) -> [NotebookEntry] {
        notebook.filter { $0.linkedTo == suspect }
    }

    public func toggle(_ mark: SuspectMark, for suspect: SuspectID) {
        if marks[suspect, default: []].contains(mark) {
            marks[suspect]?.remove(mark)
        } else {
            marks[suspect, default: []].insert(mark)
        }
    }

    // MARK: - Hints (tiers; they cost score, never the answer)

    public enum HintState: Equatable, Sendable {
        case revealed, available, locked(untilRemaining: Int)
    }

    public func state(of hint: Hint) -> HintState {
        if usedHints.contains(where: { $0.id == hint.id }) { return .revealed }
        if isTimed, let unlock = hint.unlockAtRemainingSeconds, remainingSeconds > Double(unlock) { return .locked(untilRemaining: unlock) }
        // Tiers are revealed in order.
        let position = caseFile.hints.firstIndex { $0.id == hint.id } ?? 0
        let previous = caseFile.hints.prefix(position)
        return previous.allSatisfy { p in usedHints.contains { $0.id == p.id } } ? .available : .locked(untilRemaining: hint.unlockAtRemainingSeconds ?? 0)
    }

    public var nextHint: Hint? {
        caseFile.hints.first { state(of: $0) == .available }
    }

    /// Reveals the next available hint (its cost is taken from the final score).
    @discardableResult
    public func useHint() -> Hint? {
        guard phase == .investigating, let hint = nextHint else { return nil }
        usedHints.append(hint)
        return hint
    }

    public var hintScoreCost: Int { usedHints.reduce(0) { $0 + $1.scoreCost } }

    // MARK: - Confrontation (see ConfrontationExchange)

    /// Faces the designated suspect. False when the case has no confrontation: straight to the verdict.
    @discardableResult
    public func confront(_ suspect: SuspectID) -> Bool {
        guard phase == .investigating || phase == .accusing, caseFile.confrontation(of: suspect) != nil else { return false }
        tick()
        phase = .confronting
        confrontation = ConfrontationState(suspect: suspect)
        return true
    }

    /// Opposes a piece of the Carnet to the open statement, or lets it go (nil).
    @discardableResult
    public func answerStatement(with piece: ItemRef?) -> Bool {
        guard phase == .confronting, let statement = openStatement else { return false }
        if let piece, !isPinned(piece) { return false }
        confrontation?.answers.append(ConfrontationAnswer(statement: statement.id, piece: piece))
        return true
    }

    /// « Maintenir »: the verdict on the suspect just faced.
    @discardableResult
    public func maintainAccusation() -> Verdict? {
        guard phase == .confronting, isConfrontationOver, let suspect = confrontation?.suspect else { return nil }
        return accuse(suspect)
    }

    /// « Revenir au dossier »: back to the phone with the time that was left.
    @discardableResult
    public func returnToFile() -> Bool {
        guard phase == .confronting, canReturnToFile else { return false }
        hasReturnedToFile = true
        confrontation = nil
        phase = .investigating
        lastTick = clock.now
        return true
    }

    // MARK: - Accusation

    /// Final answer. Possible while investigating or once the time is up.
    @discardableResult
    public func accuse(_ suspect: SuspectID) -> Verdict? {
        guard !caseFile.isAlibi, phase == .investigating || phase == .accusing || phase == .confronting, index.suspect(suspect) != nil else { return nil }
        tick()
        let verdict = Verdict.make(for: self, accused: suspect)
        self.verdict = verdict
        phase = .finished
        return verdict
    }

    /// ALIBI mode: the final answer — `holds` true for « alibi confirmé », false for « contredit ».
    @discardableResult
    public func concludeAlibi(holds: Bool) -> Verdict? {
        guard caseFile.isAlibi, phase == .investigating || phase == .accusing,
              let person = caseFile.suspects.first?.id else { return nil }
        tick()
        let verdict = Verdict.make(for: self, accused: person, alibiAnswer: holds)
        self.verdict = verdict
        phase = .finished
        return verdict
    }

    // MARK: - Evidence

    /// Everything the evidence needs has been on screen (or any one item, for `anyOf`).
    public func isSeen(_ evidence: Evidence) -> Bool {
        evidence.anyOf == true ? evidence.refs.contains { seen.contains($0) } : evidence.refs.allSatisfy { seen.contains($0) }
    }

    /// Officially found: seen, and at least one of its items pinned in the notebook.
    /// Looking at something is not enough — the player has to recognise it as evidence.
    public func isFound(_ evidence: Evidence) -> Bool {
        isSeen(evidence) && evidence.refs.contains(where: pinCovers)
    }

    /// A pinned photo counts for its analysis and the other way round (same picture).
    private func pinCovers(_ ref: ItemRef) -> Bool {
        if isPinned(ref) { return true }
        switch ref.kind {
        case .photoInfo: return isPinned(ItemRef(.photo, ref.id))
        case .photo: return isPinned(ItemRef(.photoInfo, ref.id))
        default: return false
        }
    }

    public var foundEvidence: [Evidence] { caseFile.evidence.filter(isFound) }
}

public struct VisibleMessage: Hashable, Sendable, Identifiable {
    public enum State: Hashable, Sendable {
        case normal
        /// Restored from the Trash by the player.
        case recovered
        /// The sender deleted it during the investigation ("Ce message a été supprimé").
        case removedBySender
    }

    public var message: Message
    public var state: State
    public var isLive = false

    public var id: String { message.id }
}

public struct ConversationSummary: Identifiable, Sendable {
    public var conversation: Conversation
    public var last: VisibleMessage?
    public var unread: Int

    public var id: String { conversation.id }
}

public struct TrashItem: Identifiable, Hashable, Sendable {
    public var message: Message
    public var conversationID: String
    public var deletedAt: Moment
    public var isRecovered: Bool

    public var id: String { message.id }
}
