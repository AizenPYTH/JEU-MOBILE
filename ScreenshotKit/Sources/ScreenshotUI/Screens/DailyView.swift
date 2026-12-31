#if os(iOS)
import SwiftUI
import UIKit
import CaseEngine

extension DailyChallenge.Format {
    var title: String {
        switch self {
        case .lie: L10n.t("daily.lie")
        case .order: L10n.t("daily.order")
        case .code: L10n.t("daily.code")
        }
    }

    /// What is asked, in one sentence.
    var instruction: String {
        switch self {
        case .lie: L10n.t("daily.lie.ask")
        case .order: L10n.t("daily.order.ask")
        case .code: L10n.t("daily.code.ask")
        }
    }
}

private extension DailyPiece.Kind {
    var symbol: String {
        switch self {
        case .message: "bubble.left"
        case .photo: "photo"
        case .ticket: "ticket"
        case .call: "phone"
        case .note: "pencil.line"
        case .mail: "envelope"
        case .agenda: "calendar"
        case .log: "list.bullet.rectangle"
        case .control: "person.text.rectangle"
        }
    }
}

// MARK: - The Bureau's folder

/// The folder of the « Défi » tab: « L'AFFAIRE DU JOUR », today's title, the days in a row, one button.
struct DailyFolder: View {
    let today: DailyToday
    let career: Career
    /// The days of the last week not finished, the most recent first.
    let missed: [DailyToday]
    let onOpen: (DailyToday) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.f("daily.kicker", today.number)).fieldLabel(Trace.Colors.red)
                Text(today.challenge.title)
                    .font(Trace.Fonts.nameLarge)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(line)
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .paper(Trace.Colors.paperCard)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("daily.card")
            Text(L10n.t("daily.promise"))
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !career.playedDays.isEmpty { DailyRecord(career: career) }
            Spacer(minLength: 0)
            Button(L10n.t(today.play.isOver ? "daily.again" : "daily.open")) { onOpen(today) }
                .buttonStyle(CTAButtonStyle(kind: .primary, onPaper: true))
                .accessibilityIdentifier("daily.open")
            if !missed.isEmpty { earlierDays }
        }
        .frame(minHeight: 280, alignment: .top)
        .folderBody()
        .accessibilityElement(children: .contain)
    }

    /// « Les jours d'avant »: a line for each challenge of the last week still to play.
    private var earlierDays: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.t("daily.late.title"))
                .fieldLabel(Trace.Colors.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(missed, id: \.day) { item in
                    Button { onOpen(item) } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(DailyDay.name(item.day) + " · " + item.challenge.format.title.capitalizedFirst)
                                    .font(Trace.Fonts.caption)
                                    .foregroundStyle(Trace.Colors.ink2)
                                Text(item.challenge.title)
                                    .font(Trace.Fonts.button)
                                    .foregroundStyle(Trace.Colors.ink)
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 8)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Trace.Colors.ink2)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, minHeight: Trace.Height.hit, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityIdentifier("daily.late.\(today.day.index - item.day.index)")
                    if item.day != missed.last?.day {
                        Rectangle().fill(Trace.Colors.ink.opacity(0.2)).frame(height: 1).accessibilityHidden(true)
                    }
                }
            }
            .padding(.horizontal, 14)
            .paper(Trace.Colors.paperCard)
        }
        .padding(.top, 8)
        .accessibilityElement(children: .contain)
    }

    private var line: String {
        let state = today.play.isOver ? L10n.t(today.play.solved ? "daily.card.solved" : "daily.card.explained")
            : today.challenge.format.title.capitalizedFirst + " · " + L10n.t("daily.card.minute")
        guard today.streak > 1 else { return state }
        return state + (today.play.isOver ? " " : " · ") + L10n.f("daily.streak", today.streak)
    }
}

/// The last seven days, then the series and the first tries: what regular players build.
struct DailyRecord: View {
    let career: Career

    var body: some View {
        let today = career.today.index
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                ForEach((today - 6)...today, id: \.self) { index in
                    let done = career.playedDays.contains(DayStamp(index: index))
                    VStack(spacing: 4) {
                        Text(verbatim: DailyDay.letter(DayStamp(index: index)))
                            .font(Trace.Fonts.caption)
                            .foregroundStyle(Trace.Colors.ink2)
                        Image(systemName: done ? "checkmark" : "minus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(done ? Trace.Colors.paperCard : Trace.Colors.ink.opacity(0.35))
                            .frame(maxWidth: .infinity, minHeight: 28)
                            .background(done ? Trace.Colors.green : Trace.Colors.ink.opacity(0.07))
                            .overlay(Rectangle().strokeBorder(index == today ? Trace.Colors.red : .clear, lineWidth: 2))
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(L10n.f("daily.a11y.week", ((today - 6)...today).filter { career.playedDays.contains(DayStamp(index: $0)) }.count)))
            VStack(alignment: .leading, spacing: 0) {
                LeaderLine(label: L10n.t("stats.streak"), value: L10n.f("stats.days", career.streak))
                LeaderLine(label: L10n.t("stats.bestStreak"), value: L10n.f("stats.days", career.bestStreak))
                if let rate = career.successRate(.daily) {
                    LeaderLine(label: L10n.t("daily.firstTries"),
                               value: "\(career.events.filter { $0.mode == .daily && $0.clean }.count)/\(career.finished(.daily))")
                    LeaderLine(label: L10n.t("daily.rate"), value: "\(rate) %")
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper(Trace.Colors.paperCard)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("daily.record")
    }
}

// MARK: - The challenge

/// One sheet, one question, two tries, then the explanation. Pieces are drawn by the app. No clock.
struct DailyView: View {
    let onClose: () -> Void

    @State private var today: DailyToday
    /// `lie`: the chosen piece; `order`: the pieces in the order they were touched.
    @State private var chosen: [String] = []
    @State private var digits = ""
    @State private var shake = 0
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false
    @AccessibilityFocusState private var verdictFocused: Bool

    init(today: DailyToday, onClose: @escaping () -> Void) {
        self.onClose = onClose
        _today = State(initialValue: today)
    }

    private var challenge: DailyChallenge { today.challenge }
    private var play: DailyPlay { today.play }
    private var still: Bool { systemReduceMotion || appReduceMotion }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackLink(title: L10n.t("tab.bureau"), identifier: "daily.back", action: onClose)
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        statement
                        if play.isOver {
                            verdict.id("verdict")
                        }
                        if challenge.format == .order, play.isOver {
                            solution
                        } else {
                            pieces
                        }
                        if !play.isOver {
                            answerArea
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
                .scrollBounceBehavior(.basedOnSize)
                .onChange(of: play.isOver) { _, over in
                    guard over else { return }
                    withAnimation(still ? nil : Trace.Motion.standard) { proxy.scrollTo("verdict", anchor: .center) }
                    verdictFocused = true
                }
            }
        }
        .background(DeskBackdrop())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("daily.view")
    }

    // MARK: The question

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(today.isLate ? L10n.f("daily.late.kicker", DailyDay.name(today.day), today.number) : L10n.f("daily.kicker", today.number))
                .fieldLabel(Trace.Colors.ivory2)
            Text(challenge.title)
                .font(Trace.Fonts.title)
                .foregroundStyle(Trace.Colors.ivory)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("daily.title")
            if !play.isOver {
                Text(challenge.format.instruction)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ivoryMid)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var statement: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(challenge.format == .lie ? challenge.who ?? "" : challenge.format.title).fieldLabel(Trace.Colors.red)
            Text(challenge.format == .lie ? L10n.quoted(challenge.context) : challenge.context)
                .font(challenge.format == .lie ? Trace.Fonts.quote : Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .paper()
        .accessibilityElement(children: .combine)
    }

    private var pieces: some View {
        VStack(spacing: 10) {
            ForEach(challenge.pieces) { piece in
                if challenge.format == .code || play.isOver {
                    DailyPieceCard(piece: piece, mark: play.isOver && challenge.answer == [piece.id] ? .key : .none)
                        .accessibilityElement(children: .combine)
                } else {
                    Button { touch(piece) } label: { DailyPieceCard(piece: piece, mark: mark(of: piece)) }
                        .buttonStyle(PressableStyle())
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(chosen.contains(piece.id) ? [.isButton, .isSelected] : .isButton)
                        .accessibilityIdentifier("daily.piece.\(piece.id)")
                }
            }
        }
    }

    private func mark(of piece: DailyPiece) -> DailyPieceCard.Mark {
        if challenge.format == .lie {
            if chosen == [piece.id] { return .chosen }
            return play.answers.contains([piece.id]) ? .discarded : .none
        }
        return chosen.firstIndex(of: piece.id).map { .rank($0 + 1) } ?? .toRank
    }

    private func touch(_ piece: DailyPiece) {
        Haptics.selection()
        if challenge.format == .lie {
            chosen = chosen == [piece.id] ? [] : [piece.id]
        } else if let index = chosen.firstIndex(of: piece.id) {
            // Taken back, with the ones placed after it.
            chosen.removeSubrange(index...)
        } else {
            chosen.append(piece.id)
        }
    }

    // MARK: The answer

    private var answerArea: some View {
        VStack(spacing: 16) {
            if challenge.format == .code { keypad }
            if let message = failure {
                Text(message)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ivory)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .modifier(Shake(animatableData: CGFloat(shake)))
                    .accessibilityIdentifier("daily.failure")
            }
            Button(L10n.t("daily.submit"), action: submit)
                .buttonStyle(CTAButtonStyle())
                .disabled(!isComplete)
                .accessibilityIdentifier("daily.submit")
            Text(L10n.f("n.tries", play.triesLeft))
                .font(Trace.Fonts.caption)
                .foregroundStyle(Trace.Colors.ivory2)
        }
    }

    private var current: [String] { challenge.format == .code ? digits.map(String.init) : chosen }
    private var isComplete: Bool { current.count == challenge.answer.count && !play.answers.contains(current) }

    private var failure: String? {
        guard !play.answers.isEmpty, !play.solved else { return nil }
        guard let placed = play.wellPlaced(in: challenge) else { return L10n.t("daily.wrong.lie") }
        return L10n.f(challenge.format == .order ? "daily.wrong.order" : "daily.wrong.code", placed)
    }

    private func submit() {
        guard today.play.answer(current, to: challenge) else { return }
        today.streak = DailyStore.record(today)
        if play.isOver {
            AudioDirector.shared.play(.stamp)
            if play.solved { Haptics.success() } else { Haptics.selection() }
        } else {
            Haptics.warning()
            withAnimation(still ? nil : .default) { shake += 1 }
            AccessibilityNotification.Announcement(failure ?? "").post()
            if challenge.format == .code { digits = "" } else if challenge.format == .lie { chosen = [] }
        }
    }

    private static let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "⌫"]

    private var keypad: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                ForEach(0..<4, id: \.self) { index in
                    Text(index < digits.count ? String(Array(digits)[index]) : "–")
                        .font(Trace.Fonts.caseTitle)
                        .foregroundStyle(index < digits.count ? Trace.Colors.ink : Trace.Colors.ink2)
                        .frame(width: 48, height: 58)
                        .paper(Trace.Colors.paperCard)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(L10n.t("daily.typed")))
            .accessibilityValue(Text(digits.map(String.init).joined(separator: " ")))
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(84), spacing: 10), count: 3), spacing: 10) {
                ForEach(Self.keys, id: \.self) { key in
                    if key.isEmpty {
                        Color.clear.frame(height: 50).accessibilityHidden(true)
                    } else {
                        Button { press(key) } label: {
                            Text(key)
                                .font(Trace.Fonts.dataLarge)
                                .foregroundStyle(Trace.Colors.ivory)
                                .frame(width: 84, height: 50)
                                .benCard(radius: Trace.Radius.button)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(PressableStyle())
                        .accessibilityLabel(Text(key == "⌫" ? L10n.t("daily.erase") : key))
                        .accessibilityIdentifier("daily.key.\(key == "⌫" ? "erase" : key)")
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func press(_ key: String) {
        AudioDirector.shared.play(.key, volume: 0.5)
        if key == "⌫" { _ = digits.popLast() } else if digits.count < 4 { digits += key }
    }

    // MARK: After

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 14) {
            StampMark(text: L10n.t(play.solved ? "daily.stamp.solved" : "daily.stamp.explained"),
                      color: play.solved ? Trace.Colors.green : Trace.Colors.ink2, size: 16, angle: -2)
                .accessibilityIdentifier("daily.result")
                .accessibilityFocused($verdictFocused)
            if challenge.format == .code {
                Text(challenge.answer.joined(separator: " "))
                    .font(Trace.Fonts.caseTitle)
                    .foregroundStyle(Trace.Colors.ink)
            }
            if let explanation = challenge.explanation {
                Text(explanation)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("daily.explanation")
            }
            if today.isLate {
                Text(L10n.t("daily.late.note")).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                if today.streak > 1 {
                    Text(L10n.f("daily.streak", today.streak)).font(Trace.Fonts.data).foregroundStyle(Trace.Colors.ink2)
                }
                Text(L10n.t("daily.tomorrow")).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink2)
            }
            ShareButton(content: DailyShare.content(today), style: CTAButtonStyle(onPaper: true), identifier: "daily.share")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .paper()
    }

    /// The five pieces in their right order, each with its reason.
    private var solution: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(challenge.answer.enumerated()), id: \.offset) { index, id in
                if let piece = challenge.pieces.first(where: { $0.id == id }) {
                    if index > 0, let reason = challenge.steps?[safe: index - 1] {
                        Text(reason)
                            .font(Trace.Fonts.callout)
                            .foregroundStyle(Trace.Colors.ivoryMid)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.leading, 16)
                    }
                    DailyPieceCard(piece: piece, mark: .rank(index + 1))
                        .accessibilityElement(children: .combine)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("daily.solution")
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

// MARK: - A piece

/// One piece on its slip: what it is, where it comes from, its words.
struct DailyPieceCard: View {
    enum Mark: Equatable { case none, chosen, discarded, key, toRank, rank(Int) }

    let piece: DailyPiece
    let mark: Mark

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Label {
                    Text(piece.source).font(Trace.Fonts.fieldValue).fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: piece.kind.symbol).font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
                }
                .foregroundStyle(Trace.Colors.ink2)
                Text(piece.text)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            badge
        }
        .padding(14)
        .paper(Trace.Colors.paperCard)
        .overlay {
            if mark == .chosen || mark == .key {
                Rectangle().strokeBorder(Trace.Colors.red, lineWidth: 2)
            }
        }
        .opacity(mark == .discarded ? 0.55 : 1)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var badge: some View {
        switch mark {
        case .none, .discarded:
            EmptyView()
        case .chosen, .key:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(Trace.Colors.red)
                .accessibilityHidden(true)
        case .toRank:
            Circle().strokeBorder(Trace.Colors.ink2, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                .frame(width: 30, height: 30)
                .accessibilityHidden(true)
        case .rank(let rank):
            Text(String(rank))
                .font(Trace.Fonts.data)
                .foregroundStyle(Trace.Colors.paperCard)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Trace.Colors.red))
                .accessibilityLabel(Text(L10n.f("daily.rank", rank)))
        }
    }
}

// MARK: - Share

/// The title and the number of tries, never the answer.
@MainActor
enum DailyShare {
    static func content(_ today: DailyToday) -> ShareContent {
        let solved = today.play.solved
        let result = solved ? L10n.f("daily.share.solved", today.play.answers.count) : L10n.t("daily.share.missed")
        let streak = today.streak > 1 ? [L10n.f("daily.streak", today.streak)] : []
        return ShareContent(kicker: L10n.f("daily.kicker", today.number), title: today.challenge.title,
                            stamp: L10n.t(solved ? "daily.stamp.solved" : "daily.stamp.explained"), solved: solved,
                            mark: solved ? "\(today.play.answers.count)/\(DailyPlay.tries)" : "—",
                            lines: [result] + streak,
                            question: L10n.t("daily.share.question"),
                            message: [L10n.f("daily.share.title", today.number), result, L10n.t("daily.share.question")]
                                .joined(separator: "\n"))
    }
}

// MARK: - Days

/// « Hier », « Vendredi »: a day of the last week, from today.
@MainActor
enum DailyDay {
    static func name(_ day: DayStamp) -> String {
        if let today = DailyStore.today()?.day, today.previous == day { return L10n.t("daily.yesterday") }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.english ? "en" : "fr")
        // Foundation counts from Sunday, `DayStamp` from Monday.
        return formatter.standaloneWeekdaySymbols[(day.weekday + 1) % 7].capitalizedFirst
    }

    /// « L », « M »…
    static func letter(_ day: DayStamp) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.english ? "en" : "fr")
        return formatter.veryShortStandaloneWeekdaySymbols[(day.weekday + 1) % 7].uppercased()
    }
}
#endif
