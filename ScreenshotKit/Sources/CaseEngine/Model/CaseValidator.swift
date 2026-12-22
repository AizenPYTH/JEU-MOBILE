/// A problem in a case file. Case issues are bugs: tests fail on any of them.
public struct CaseIssue: Sendable, Hashable, CustomStringConvertible {
    public var caseID: String
    public var message: String

    public var description: String { "[\(caseID)] \(message)" }
}

/// Cross-checks a case: unique ids, every reference points to something, the solution is a
/// suspect, evidence exists for the culprit, live events are well formed…
public enum CaseValidator {
    public static func validate(_ file: CaseFile) -> [CaseIssue] {
        var issues: [CaseIssue] = []
        func fail(_ message: String) { issues.append(CaseIssue(caseID: file.id, message: message)) }

        if file.durationSeconds <= 0 { fail("durationSeconds must be > 0") }
        if file.devices.isEmpty { fail("a case needs at least one device") }
        // One number space: main cases 1–100, ALIBI checks 101–200 (shown « ALIBI #001 »), story
        // cases 201–300.
        let range = file.isAlibi ? 101...200 : file.isStory ? 201...300 : 1...100
        if !range.contains(file.number) { fail("case number \(file.number): main cases are 1–100, ALIBI 101–200, story 201–300") }
        if file.isAlibi {
            if file.suspects.count != 1 { fail("an ALIBI case has exactly one person (one suspect)") }
        } else if file.suspects.count < 2 {
            fail("a case needs at least two suspects")
        }

        // Global id uniqueness (all references share one namespace).
        var seen: [String: String] = [:]
        func register(_ id: String, _ what: String) {
            if let other = seen[id] { fail("duplicate id '\(id)' (\(what) and \(other))") } else { seen[id] = what }
        }

        var known = Set<ItemRef>()
        // The same person can be in several seized phones, under the same id.
        var people = Set<ContactID>()
        for device in file.devices {
            if Set(device.contacts.map(\.id)).count != device.contacts.count { fail("device '\(device.id)' has the same contact twice") }
            register(device.id, "device")
            let contactIDs = Set(device.contacts.map(\.id)).union([ownerContactID])
            let placeIDs = Set(device.places.map(\.id))
            let photoIDs = Set(device.photos.map(\.id))
            let conversationIDs = Set(device.conversations.map(\.id))

            for contact in device.contacts {
                if people.insert(contact.id).inserted { register(contact.id, "contact") }
                known.insert(ItemRef(.contact, contact.id))
            }
            for place in device.places {
                register(place.id, "place")
                if !(0...1).contains(place.x) || !(0...1).contains(place.y) { fail("place '\(place.id)' is off the map") }
                if (place.latitude == nil) != (place.longitude == nil) { fail("place '\(place.id)' needs both latitude and longitude") }
                if let lat = place.latitude, let lon = place.longitude, !(-90...90).contains(lat) || !(-180...180).contains(lon) {
                    fail("place '\(place.id)' has invalid coordinates")
                }
            }
            var messageIDs = Set<String>()
            for conversation in device.conversations {
                register(conversation.id, "conversation")
                if conversation.participants.isEmpty { fail("conversation '\(conversation.id)' has no participant") }
                for p in conversation.participants where !contactIDs.contains(p) {
                    fail("conversation '\(conversation.id)' has unknown participant '\(p)'")
                }
                for m in conversation.messages {
                    register(m.id, "message"); messageIDs.insert(m.id); known.insert(ItemRef(.message, m.id))
                    if !contactIDs.contains(m.from) { fail("message '\(m.id)' from unknown contact '\(m.from)'") }
                    if m.text == nil && m.photo == nil { fail("message '\(m.id)' is empty") }
                    if let p = m.photo, !photoIDs.contains(p) { fail("message '\(m.id)' has unknown photo '\(p)'") }
                    if let d = m.deletedAt, d < m.at { fail("message '\(m.id)' deleted before being sent") }
                }
                if let draft = conversation.draft {
                    register(draft.id, "draft"); known.insert(ItemRef(.draft, draft.id))
                }
            }
            for call in device.calls {
                register(call.id, "call"); known.insert(ItemRef(.call, call.id))
                if !contactIDs.contains(call.contact) { fail("call '\(call.id)' with unknown contact '\(call.contact)'") }
            }
            for track in device.tracks {
                register(track.id, "track"); known.insert(ItemRef(.track, track.id))
                if !contactIDs.contains(track.contact) { fail("track '\(track.id)' of unknown contact '\(track.contact)'") }
                for point in track.points {
                    register(point.id, "track point")
                    if !placeIDs.contains(point.place) { fail("track point '\(point.id)' at unknown place '\(point.place)'") }
                }
                if track.points.isEmpty { fail("track '\(track.id)' has no point") }
            }
            for photo in device.photos {
                register(photo.id, "photo")
                known.insert(ItemRef(.photo, photo.id)); known.insert(ItemRef(.photoInfo, photo.id))
                if photo.source == .received && (photo.from == nil || photo.receivedAt == nil) {
                    fail("received photo '\(photo.id)' needs 'from' and 'receivedAt'")
                }
                if let from = photo.from, !contactIDs.contains(from) { fail("photo '\(photo.id)' from unknown contact '\(from)'") }
                if !Photo.scenes.contains(photo.scene) { fail("photo '\(photo.id)' has an unknown scene '\(photo.scene)'") }
            }
            for event in device.calendar { register(event.id, "calendar event"); known.insert(ItemRef(.calendar, event.id)) }
            for note in device.notes { register(note.id, "note"); known.insert(ItemRef(.note, note.id)) }
            for mail in device.mails { register(mail.id, "mail"); known.insert(ItemRef(.mail, mail.id)) }
            for entry in device.browser { register(entry.id, "browser entry"); known.insert(ItemRef(.browser, entry.id)) }
            for app in AppID.allCases { known.insert(ItemRef(.app, app.rawValue)) }

            for event in device.liveEvents {
                register(event.id, "live event")
                if event.afterSeconds < 0 || event.afterSeconds >= file.durationSeconds {
                    fail("live event '\(event.id)' happens outside the investigation")
                }
                switch event.kind {
                case .message:
                    guard let c = event.conversation, conversationIDs.contains(c), let m = event.message else {
                        fail("live message '\(event.id)' needs a known 'conversation' and a 'message'"); break
                    }
                    register(m.id, "live message"); messageIDs.insert(m.id); known.insert(ItemRef(.message, m.id))
                    if !contactIDs.contains(m.from) { fail("live message '\(m.id)' from unknown contact '\(m.from)'") }
                case .call:
                    guard let call = event.call else { fail("live call '\(event.id)' needs a 'call'"); break }
                    register(call.id, "live call"); known.insert(ItemRef(.call, call.id))
                    if !contactIDs.contains(call.contact) { fail("live call '\(event.id)' with unknown contact") }
                case .deletion:
                    if event.deletesMessage == nil || event.conversation == nil {
                        fail("deletion '\(event.id)' needs 'conversation' and 'deletesMessage'")
                    }
                case .reminder:
                    break
                case .typing:
                    let people = event.conversation.flatMap { id in device.conversations.first { $0.id == id } }?.participants ?? []
                    if event.from.map({ people.contains($0) }) != true { fail("typing '\(event.id)' needs 'conversation' and one of its people in 'from'") }
                    if event.lastsSeconds == nil { fail("typing '\(event.id)' needs 'lastsSeconds'") }
                }
                if let lasts = event.lastsSeconds {
                    if !(4...12).contains(lasts) { fail("live event '\(event.id)' lasts \(lasts) s (4 to 12)") }
                    let end = event.afterSeconds + lasts
                    if end >= file.durationSeconds { fail("live event '\(event.id)' ends after the investigation") }
                    // One thing at a time.
                    if let other = device.liveEvents.first(where: { $0.id != event.id && (event.afterSeconds - 6...end + 2).contains($0.afterSeconds) }) {
                        fail("live events '\(event.id)' and '\(other.id)' come together")
                    }
                }
            }
            for event in device.liveEvents where event.kind == .deletion {
                if let target = event.deletesMessage, !messageIDs.contains(target) {
                    fail("deletion '\(event.id)' targets unknown message '\(target)'")
                }
                // A deleted message costs time to recover: never what the case is solved with.
                if file.evidence.contains(where: { $0.importance == .key && $0.refs.contains { $0.id == event.deletesMessage } }) {
                    fail("deletion '\(event.id)' takes a key piece away")
                }
            }
            for lock in device.lockedApps where lock.code.isEmpty { fail("empty code for locked app '\(lock.app.rawValue)'") }
        }

        // Coherence: what is stored on the phone happened before it was handed over (calendar events
        // may be in the future; live events happen during the investigation).
        let handedOver = file.phoneStartTime
        for device in file.devices {
            func future(_ at: Moment, _ what: String) { if at > handedOver { fail("\(what) is after the phone was handed over (\(at))") } }
            for c in device.conversations {
                for m in c.messages {
                    future(m.at, "message '\(m.id)'")
                    if let d = m.deletedAt { future(d, "deletion of '\(m.id)'") }
                    if m.from != ownerContactID, !c.participants.contains(m.from) {
                        fail("message '\(m.id)' is from '\(m.from)', who is not in conversation '\(c.id)'")
                    }
                }
                if let d = c.draft { future(d.at, "draft '\(d.id)'") }
            }
            for call in device.calls { future(call.at, "call '\(call.id)'") }
            for photo in device.photos {
                future(photo.takenAt, "photo '\(photo.id)'")
                if let r = photo.receivedAt {
                    future(r, "reception of photo '\(photo.id)'")
                    if r < photo.takenAt { fail("photo '\(photo.id)' is received before it was taken") }
                }
            }
            for track in device.tracks {
                for point in track.points { future(point.at, "track point '\(point.id)'") }
                if let s = track.sharingStoppedAt { future(s, "end of sharing of '\(track.id)'") }
            }
            for note in device.notes {
                future(note.modifiedAt, "note '\(note.id)'")
                if note.modifiedAt < note.createdAt { fail("note '\(note.id)' is modified before it was created") }
            }
            for mail in device.mails { future(mail.at, "mail '\(mail.id)'") }
            for entry in device.browser { future(entry.at, "browser entry '\(entry.id)'") }
            if let battery = device.batteryPercent, !(1...100).contains(battery) { fail("device '\(device.id)' has an invalid battery level") }
            // A message sent with a photo: the photo exists by then.
            let photos = Dictionary(device.photos.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
            for c in device.conversations {
                for m in c.messages {
                    if let p = m.photo.flatMap({ photos[$0] }), p.takenAt > m.at { fail("message '\(m.id)' sends photo '\(p.id)' before it was taken") }
                }
            }
        }
        for step in file.solution.reveal where step.at > handedOver.adding(seconds: 86_400) {
            fail("reveal step « \(step.text.prefix(24)) » is long after the investigation")
        }

        let suspectIDs = Set(file.suspects.map(\.id))
        for suspect in file.suspects {
            register(suspect.id, "suspect")
            if !file.devices.contains(where: { $0.contacts.contains { $0.id == suspect.contact } }) {
                fail("suspect '\(suspect.id)' has no contact '\(suspect.contact)'")
            }
        }
        if !suspectIDs.contains(file.solution.culprit) { fail("the culprit '\(file.solution.culprit)' is not a suspect") }

        for evidence in file.evidence {
            register(evidence.id, "evidence")
            if evidence.refs.isEmpty { fail("evidence '\(evidence.id)' has no reference") }
            for ref in evidence.refs where !known.contains(ref) { fail("evidence '\(evidence.id)' references unknown '\(ref)'") }
            for s in evidence.suspects where !suspectIDs.contains(s) { fail("evidence '\(evidence.id)' about unknown suspect '\(s)'") }
        }
        let keyAboutCulprit = file.evidence.filter { $0.importance == .key && $0.suspects.contains(file.solution.culprit) }
        if keyAboutCulprit.count < 2 { fail("the culprit needs at least 2 key pieces of evidence (found \(keyAboutCulprit.count))") }
        if !file.evidence.contains(where: { $0.importance == .falseLead }) { fail("a case needs at least one false lead") }

        // Places revealed by an item: every reference must exist.
        for device in file.devices {
            for place in device.places {
                for ref in place.revealedBy ?? [] where !known.contains(ref) {
                    fail("place '\(place.id)' is revealed by unknown '\(ref)'")
                }
            }
        }

        // Challenge levels.
        for (level, seconds) in file.challengeDurations ?? [:] {
            if Challenge(rawValue: level) == nil { fail("unknown challenge level '\(level)'") }
            if seconds <= 0 { fail("challenge '\(level)' needs a positive duration") }
        }

        // The first lead says where to start, never who.
        if let lead = file.firstLead {
            if lead.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { fail("the first lead is empty") }
            let culprit = file.suspects.first { $0.id == file.solution.culprit }
            let name = culprit.flatMap { s in file.devices.lazy.compactMap { $0.contacts.first { $0.id == s.contact } }.first }?.name
            let words = Set(lead.lowercased().split { !$0.isLetter }.map(String.init))
            for part in (name ?? "").lowercased().split(separator: " ") where part.count > 2 && words.contains(String(part)) {
                fail("the first lead names the culprit (« \(part) »)")
            }
        }

        if let briefing = file.briefing {
            let words = briefing.text.split(whereSeparator: \.isWhitespace).count
            if !(1...CaseBriefing.longest).contains(briefing.seconds) || words > briefing.seconds * 4 {
                fail("the briefing lasts \(briefing.seconds) s for \(words) words")
            }
            let spoken = Set(briefing.text.lowercased().split { !$0.isLetter }.map(String.init))
            for suspect in file.suspects {
                let name = file.devices.lazy.compactMap { $0.contacts.first { $0.id == suspect.contact } }.first?.name ?? ""
                // A family name can be the victim's own: the first name is what designates someone.
                if let first = name.lowercased().split(whereSeparator: { !$0.isLetter }).first, spoken.contains(String(first)) {
                    fail("the briefing names a suspect (« \(first) »)")
                }
            }
        }
        validateOpening(file, fail: fail)
        validateRelative(file, known: known, fail: fail)
        validateConfrontations(file, known: known, fail: fail)
        validateEpilogue(file, fail: fail)
        for device in file.devices {
            for m in device.conversations.flatMap(\.messages) + device.liveEvents.compactMap(\.message) {
                guard let voice = m.voice else { continue }
                if m.text?.isEmpty ?? true { fail("voice message '\(m.id)' has no transcript") }
                if m.photo != nil { fail("voice message '\(m.id)' also has a photo") }
                if !(1...60).contains(voice.seconds) { fail("voice message '\(m.id)' lasts \(voice.seconds) s") }
                // About 3 words a second is a fast speaker: a shorter length would be impossible to record.
                let words = (m.text ?? "").split(whereSeparator: \.isWhitespace).count
                if words > voice.seconds * 4 { fail("voice message '\(m.id)': \(words) words do not fit in \(voice.seconds) s") }
            }
        }

        if let dossier = file.dossier, let subject = dossier.subjectContact,
           !file.devices.contains(where: { $0.contacts.contains { $0.id == subject } }) {
            fail("the dossier's subject '\(subject)' is not a contact")
        }

        for hint in file.hints {
            register(hint.id, "hint")
            if hint.scoreCost < 0 { fail("hint '\(hint.id)' has a negative cost") }
        }
        let evidenceIDs = Set(file.evidence.map(\.id))
        for step in file.solution.reveal {
            if let e = step.evidence, !evidenceIDs.contains(e) { fail("reveal step references unknown evidence '\(e)'") }
        }
        if file.solution.reveal.isEmpty { fail("the solution needs reveal steps") }
        for id in file.minimalPath ?? [] {
            guard let evidence = file.evidence.first(where: { $0.id == id }) else { fail("minimalPath references unknown evidence '\(id)'"); continue }
            if evidence.importance == .falseLead { fail("minimalPath contains the false lead '\(id)'") }
        }
        if let path = file.minimalPath {
            let keys = file.evidence.filter { path.contains($0.id) && $0.importance == .key && $0.suspects.contains(file.solution.culprit) }
            if keys.count < 2 { fail("minimalPath needs at least 2 key pieces about the culprit") }
        }
        if file.isAlibi {
            if file.claim == nil { fail("an ALIBI case needs a 'claim'") }
            if file.solution.alibiHolds == nil { fail("an ALIBI case needs 'solution.alibiHolds'") }
            if let claim = file.claim {
                if claim.to <= claim.from { fail("the claim ends before it starts") }
                if !file.devices.contains(where: { $0.contacts.contains { $0.id == claim.person } }) {
                    fail("the claim's person '\(claim.person)' is not a contact")
                }
                if let suspect = file.suspects.first, suspect.contact != claim.person {
                    fail("the ALIBI suspect must be the person of the claim")
                }
            }
        } else if file.claim != nil || file.solution.alibiHolds != nil {
            fail("'claim' and 'alibiHolds' belong to ALIBI cases")
        }
        for suspect in file.suspects {
            if let e = suspect.alibiEvidence, !evidenceIDs.contains(e) { fail("suspect '\(suspect.id)' alibi references unknown evidence '\(e)'") }
            if !file.isAlibi && suspect.id != file.solution.culprit && suspect.alibi == nil { fail("innocent suspect '\(suspect.id)' needs an alibi") }
        }
        for device in file.devices {
            for event in device.liveEvents {
                if let ref = event.opens, !known.contains(ref) { fail("live event '\(event.id)' opens unknown '\(ref)'") }
            }
        }
        return issues
    }

    /// The opening never gives a clue away: its message is in the phone, is no evidence, does not
    /// come from the culprit and does not name them (an ALIBI has no culprit to hide).
    private static func validateOpening(_ file: CaseFile, fail: (String) -> Void) {
        guard let opening = file.opening else { return }
        let found = file.devices.lazy.compactMap { device in
            device.conversations.lazy.flatMap(\.messages).first { $0.id == opening.message }.map { (device, $0) }
        }.first
        guard let (device, message) = found else { fail("the opening shows unknown message '\(opening.message)'"); return }
        if message.isFromOwner { fail("the opening's message is sent by the phone's owner") }
        if message.deletedAt != nil { fail("the opening shows a deleted message") }
        let text = opening.excerpt ?? message.text ?? ""
        if text.isEmpty { fail("the opening's message has no text") }
        if text.count > OpeningNotice.maximumLength { fail("the opening is too long to be read (\(text.count) characters)") }
        if let excerpt = opening.excerpt, message.text?.hasPrefix(excerpt) != true { fail("the opening's excerpt is not the beginning of its message") }
        if file.evidence.contains(where: { $0.refs.contains(ItemRef(.message, message.id)) }) { fail("the opening gives evidence away") }
        guard !file.isAlibi, let culprit = file.suspects.first(where: { $0.id == file.solution.culprit }) else { return }
        if message.from == culprit.contact { fail("the opening's message comes from the culprit") }
        let name = device.contacts.first { $0.id == culprit.contact }?.name ?? ""
        let words = Set(text.lowercased().split { !$0.isLetter }.map(String.init))
        for part in name.lowercased().split(separator: " ") where part.count > 2 && words.contains(String(part)) {
            fail("the opening names the culprit (« \(part) »)")
        }
    }

    /// The relative guides, never concludes: 4 to 6 short questions, each answered by something that
    /// is in the phone, and the culprit is never named.
    private static func validateRelative(_ file: CaseFile, known: Set<ItemRef>, fail: (String) -> Void) {
        guard let relative = file.relative else { return }
        if file.isAlibi { fail("an ALIBI case has no relative") }
        if !Relative.questionCount.contains(relative.questions.count) { fail("the relative asks \(relative.questions.count) questions (4 to 6)") }
        if Set(relative.questions.map(\.id)).count != relative.questions.count { fail("two questions of the relative share an id") }
        if relative.afterSeconds < 0 || relative.afterSeconds >= file.durationSeconds / 2 { fail("the relative writes too late") }
        let contacts = file.devices.flatMap(\.contacts)
        if let id = relative.contact, !contacts.contains(where: { $0.id == id }) { fail("the relative's contact '\(id)' is unknown") }
        let culprit = file.suspects.first { $0.id == file.solution.culprit }
        if let contact = relative.contact, contact == culprit?.contact { fail("the relative is the culprit") }
        for question in relative.questions {
            if question.accepts.isEmpty { fail("the relative's question '\(question.id)' has no answer") }
            for ref in question.accepts where !known.contains(ref) { fail("the relative's question '\(question.id)' accepts unknown '\(ref)'") }
        }
        if let lie = relative.lie {
            if let question = relative.questions.first(where: { $0.id == lie.question }) {
                if lie.proof.isEmpty || !lie.proof.allSatisfy(question.accepts.contains) { fail("the relative's lie cannot be proved with its question") }
            } else {
                fail("the relative's lie names unknown question '\(lie.question)'")
            }
        }
        let name = contacts.first { $0.id == culprit?.contact }?.name ?? ""
        let parts = name.lowercased().split(separator: " ").filter { $0.count > 2 }.map(String.init)
        for text in [relative.intro, relative.closing] + relative.questions.flatMap({ [$0.text, $0.reaction, $0.otherwise] }) {
            if text.isEmpty { fail("the relative writes an empty message") }
            if text.count > Relative.longestText { fail("the relative's message « \(text.prefix(24))… » is too long (\(text.count))") }
            let words = Set(text.lowercased().split { !$0.isLetter }.map(String.init))
            for part in parts where words.contains(part) { fail("the relative names the culprit (« \(part) »)") }
        }
    }

    /// One per suspect, all built the same way and about as long: nothing tells the culprit from the
    /// others. The gestures describe, and no word of the exchange gives the verdict.
    private static func validateConfrontations(_ file: CaseFile, known: Set<ItemRef>, fail: (String) -> Void) {
        guard let confrontations = file.confrontations else { return }
        if file.isAlibi { fail("an ALIBI case has no confrontation") }
        if confrontations.map(\.suspect).sorted() != file.suspects.map(\.id).sorted() { fail("every suspect needs one confrontation") }
        let culprit = file.suspects.first { $0.id == file.solution.culprit }
        let culpritName = file.devices.flatMap(\.contacts).first { $0.id == culprit?.contact }?.name.lowercased() ?? ""
        let parts = culpritName.split(separator: " ").filter { $0.count > 2 }.map(String.init)
        let judging: Set<String> = ["ment", "mens", "mentir", "menteur", "menteuse", "mensonge", "coupable", "innocent", "innocente"]
        var lengths: [Int] = []
        for confrontation in confrontations {
            let who = confrontation.suspect
            if confrontation.statements.count != Confrontation.statementCount { fail("the confrontation of '\(who)' needs \(Confrontation.statementCount) statements") }
            if Set(confrontation.statements.map(\.id)).count != confrontation.statements.count { fail("two statements of '\(who)' share an id") }
            for statement in confrontation.statements {
                if statement.pieces.isEmpty { fail("statement '\(statement.id)' has no piece to answer it") }
                for ref in statement.pieces where !known.contains(ref) { fail("statement '\(statement.id)' accepts unknown '\(ref)'") }
            }
            for reply in confrontation.replies {
                if reply.text.isEmpty || reply.gesture.isEmpty { fail("the confrontation of '\(who)' has an empty reply") }
                if reply.text.count > Confrontation.longestText { fail("'\(who)' talks too long (\(reply.text.count)): « \(reply.text.prefix(30))… »") }
                let words = Set(reply.gesture.lowercased().split { !$0.isLetter }.map(String.init))
                if !words.isDisjoint(with: judging) { fail("a gesture of '\(who)' judges: « \(reply.gesture) »") }
            }
            lengths.append(confrontation.replies.reduce(0) { $0 + $1.text.count + $1.gesture.count })
            guard who != file.solution.culprit else { continue }
            // Read on a failed report: it never names the culprit.
            for text in ConfrontationOutcome.allCases.map({ confrontation.afterwards[$0] }) {
                let words = Set(text.lowercased().split { !$0.isLetter }.map(String.init))
                for part in parts where words.contains(part) { fail("the report on '\(who)' names the culprit (« \(part) »)") }
            }
        }
        if let shortest = lengths.min(), let longest = lengths.max(), Double(longest) > Double(shortest) * 1.35 {
            fail("the confrontations are too uneven (\(shortest) to \(longest) characters)")
        }
    }
}
