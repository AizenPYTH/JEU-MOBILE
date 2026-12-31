#if os(iOS)
import SwiftUI
import CaseEngine

// The career on the Bureau and in the investigator's file: rank, streak, the week's objectives, what was
// just earned, the recent activity, the statistics and the distinctions.

/// A thin progress bar in ink (paper) or ivory (desk).
struct ProgressLine: View {
    let value: Double
    var color: Color = Trace.Colors.ink
    var height: CGFloat = 4

    var body: some View {
        Capsule()
            .fill(color.opacity(0.18))
            .frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule().fill(color).frame(width: geo.size.width * min(1, max(0, value)))
                }
            }
            .accessibilityHidden(true)
    }
}

/// The Bureau's strip: the rank and the way to the next one, then three figures. Touched: the file.
struct DutyStrip: View {
    let career: Career
    let feminine: Bool
    let distinctions: Int
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let solved = career.solved(.investigation)
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(career.rank.title(feminine: feminine)).fieldLabel(Trace.Colors.kraft)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Trace.Colors.ivory2)
                            .accessibilityHidden(true)
                    }
                    ProgressLine(value: career.rank.progress(solved: solved), color: Trace.Colors.kraft)
                    Text(RankText.next(career.rank, solved: solved, feminine: feminine))
                        .font(Trace.Fonts.caption)
                        .foregroundStyle(Trace.Colors.ivoryMid)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                let layout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
                layout {
                    figure("\(solved)/\(career.totals[.investigation] ?? 0)", L10n.t("duty.cases"), symbol: "folder.fill")
                    figure("\(career.streak)", L10n.f("duty.streak", career.streak), symbol: "flame.fill")
                    figure("\(distinctions)/\(Distinction.allCases.count)", L10n.t("duty.distinctions"), symbol: "rosette")
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .benCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("home.duty")
    }

    private func figure(_ value: String, _ label: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 5) {
                Image(systemName: symbol).font(.system(size: 12, weight: .semibold)).foregroundStyle(Trace.Colors.kraft).accessibilityHidden(true)
                Text(verbatim: value).font(Trace.Fonts.dataLarge).foregroundStyle(Trace.Colors.ivory)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            Text(label).font(Trace.Fonts.caption).foregroundStyle(Trace.Colors.ivory2)
                .lineLimit(2).multilineTextAlignment(.leading).minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum RankText {
    /// « Encore 1 dossier résolu pour Inspecteur », or « Rang maximal atteint. »
    static func next(_ rank: Rank, solved: Int, feminine: Bool) -> String {
        guard let threshold = rank.nextThreshold, let next = rank.next else { return L10n.t("profile.rankMax") }
        return L10n.f("profile.nextRank", L10n.f("profile.casesToGo", max(1, threshold - solved)),
                      next.title(feminine: feminine).capitalizedFirst)
    }
}

/// What was just earned: one slip on the desk, until the Bureau is left.
struct EarnedSlip: View {
    /// A new rank's title, if any.
    let rank: String?
    let distinctions: [Distinction]
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.t(rank == nil ? "earned.distinction" : "earned.rank")).fieldLabel(Trace.Colors.red)
                if let rank {
                    line("star.circle.fill", rank.capitalizedFirst, L10n.t("earned.rankDetail"))
                }
                ForEach(distinctions.prefix(3), id: \.self) { d in line(d.symbol, d.title, d.detail) }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paper(Trace.Colors.paperCard)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("home.earned")
        .onAppear {
            Haptics.success()
            AudioDirector.shared.play(.stamp, volume: 0.6)
        }
    }

    private func line(_ symbol: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.system(size: 20, weight: .semibold)).foregroundStyle(Trace.Colors.red)
                .frame(width: 28).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Trace.Fonts.deskStubTitle).foregroundStyle(Trace.Colors.ink)
                Text(detail).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink2)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// « Cette semaine »: three objectives, new on Monday.
struct WeekCard: View {
    let career: Career

    var body: some View {
        let week = career.today.week
        let objectives = WeeklyObjective.of(week: week).map { ($0, $0.value(in: career, week: week, calendar: .current)) }
        let done = objectives.allSatisfy { $0.1 >= $0.0.goal }
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.t("week.title")).fieldLabel(Trace.Colors.red).accessibilityAddTraits(.isHeader)
            ForEach(objectives, id: \.0.kind) { objective, value in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Image(systemName: value >= objective.goal ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(value >= objective.goal ? Trace.Colors.green : Trace.Colors.ink2)
                            .accessibilityHidden(true)
                        Text(objective.title)
                            .font(Trace.Fonts.body)
                            .foregroundStyle(Trace.Colors.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 6)
                        Text(verbatim: "\(value)/\(objective.goal)")
                            .font(Trace.Fonts.data)
                            .foregroundStyle(value >= objective.goal ? Trace.Colors.green : Trace.Colors.ink)
                    }
                    ProgressLine(value: Double(value) / Double(objective.goal), color: value >= objective.goal ? Trace.Colors.green : Trace.Colors.ink)
                }
                .accessibilityElement(children: .combine)
            }
            Text(L10n.t(done ? "week.done" : "week.note"))
                .font(Trace.Fonts.callout)
                .foregroundStyle(done ? Trace.Colors.green : Trace.Colors.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.week")
    }
}

/// The last things finished, whatever the mode.
struct ActivityList: View {
    let events: [CareerEvent]
    let cases: [CaseFile]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(events.enumerated()), id: \.offset) { index, event in
                if index > 0 { PaperworkRule() }
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: event.success ? "checkmark" : "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(event.success ? Trace.Colors.green : Trace.Colors.red)
                        .frame(width: 16)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: title(event)).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink)
                        Text(verbatim: "\(Self.day(event.date)) · \(detail(event))").font(Trace.Fonts.caption).foregroundStyle(Trace.Colors.ink2)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 9)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func title(_ event: CareerEvent) -> String {
        switch event.mode {
        case .investigation, .alibi:
            guard let file = cases.first(where: { $0.id == event.id }) else { return L10n.t("menu.cases") }
            return "#\(shownNumber(file.number)) · \(file.title.capitalizedFirst)"
        case .daily:
            return L10n.t("desk.mode.dailyLong")
        case .search:
            let level = SearchStore.catalog?.levels.first { $0.id == event.id }
            return L10n.t("desk.mode.search") + (level.map { " · \($0.name)" } ?? "")
        }
    }

    private func detail(_ event: CareerEvent) -> String {
        let result = L10n.t(event.success ? "activity.success" : "activity.failure")
        guard let mark = event.mark else { return result }
        if event.mode == .search { return result + " · " + String(repeating: "★", count: max(0, mark)) }
        return result + " · \(mark)/100"
    }

    static func day(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return L10n.t("activity.today") }
        if calendar.isDateInYesterday(date) { return L10n.t("daily.yesterday") }
        return dotted(date)
    }

    /// JJ.MM.AAAA
    static func dotted(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.day, .month, .year], from: date)
        return String(format: "%02ld.%02ld.%04ld", parts.day ?? 0, parts.month ?? 0, parts.year ?? 0)
    }
}

// MARK: - In the investigator's file

/// Figures of each mode, only for what was already played.
struct CareerStats: View {
    let career: Career
    let progress: SearchProgress

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: L10n.t("stats.title"), color: Trace.Colors.ink2)
            if let average = career.averageMark { LeaderLine(label: L10n.t("stats.average"), value: "\(average)/100") }
            if let rate = career.successRate(.investigation) { LeaderLine(label: L10n.t("stats.caseRate"), value: "\(rate) %") }
            LeaderLine(label: L10n.t("stats.alibis"), value: "\(career.solved(.alibi))/\(career.totals[.alibi] ?? 0)")
            if let rate = career.successRate(.alibi) { LeaderLine(label: L10n.t("stats.alibiRate"), value: "\(rate) %") }
            LeaderLine(label: L10n.t("stats.people"), value: "\(career.solved(.search))/\(career.totals[.search] ?? 0)")
            LeaderLine(label: L10n.t("stats.stars"), value: "\(career.stars)/\((career.totals[.search] ?? 0) * SearchPlay.maxStars)")
            if progress.expressGames > 0 { LeaderLine(label: L10n.t("stats.express"), value: "\(progress.expressBest)") }
            LeaderLine(label: L10n.t("stats.dailies"), value: "\(career.playedDays.count)")
            if let rate = career.successRate(.daily) { LeaderLine(label: L10n.t("stats.dailyRate"), value: "\(rate) %") }
            LeaderLine(label: L10n.t("stats.streak"), value: L10n.f("stats.days", career.streak))
            LeaderLine(label: L10n.t("stats.bestStreak"), value: L10n.f("stats.days", career.bestStreak))
            LeaderLine(label: L10n.t("stats.weeks"), value: "\(career.weeksDone.count)")
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("profile.stats")
    }
}

/// The distinctions: earned with their date, then the closest ones and how far they are.
struct DistinctionsWall: View {
    let career: Career
    let dates: [Distinction: Date]
    @State private var showsAll = false

    private static let closed = 4

    var body: some View {
        let earned = Distinction.allCases.filter { dates[$0] != nil }
        let open = Distinction.allCases.filter { dates[$0] == nil }.sorted { share($0) > share($1) }
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(title: L10n.t("profile.badges") + " · \(earned.count)/\(Distinction.allCases.count)", color: Trace.Colors.ink2)
                ProgressLine(value: Double(earned.count) / Double(Distinction.allCases.count))
            }
            ForEach(earned, id: \.self) { row($0, date: dates[$0]) }
            ForEach(showsAll ? open : Array(open.prefix(Self.closed)), id: \.self) { row($0, date: nil) }
            if open.count > Self.closed {
                Button(L10n.t(showsAll ? "distinctions.less" : "distinctions.all")) {
                    withAnimation(.easeOut(duration: 0.2)) { showsAll.toggle() }
                }
                .buttonStyle(TextLinkStyle(onPaper: true))
                .accessibilityIdentifier("profile.allDistinctions")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("profile.distinctions")
    }

    private func share(_ d: Distinction) -> Double {
        let p = d.progress(in: career)
        return Double(p.value) / Double(p.goal)
    }

    private func row(_ d: Distinction, date: Date?) -> some View {
        let progress = d.progress(in: career)
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: date == nil ? "lock.fill" : d.symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(date == nil ? Trace.Colors.ink2 : Trace.Colors.paperCard)
                .frame(width: 34, height: 34)
                .background(Circle().fill(date == nil ? Trace.Colors.ink.opacity(0.08) : Trace.Colors.red))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(d.title).font(Trace.Fonts.deskStubTitle).foregroundStyle(Trace.Colors.ink)
                Text(d.detail).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink2)
                if let date {
                    Text(verbatim: "✓ " + ActivityList.dotted(date)).font(Trace.Fonts.data).foregroundStyle(Trace.Colors.green)
                } else if progress.goal > 1 {
                    HStack(spacing: 8) {
                        ProgressLine(value: Double(progress.value) / Double(progress.goal))
                        Text(verbatim: "\(min(progress.value, progress.goal))/\(progress.goal)").font(Trace.Fonts.data).foregroundStyle(Trace.Colors.ink)
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Reminders, explained

/// What the reminders are for, before iOS' own question, or how to turn them back on after a refusal.
struct RemindersPage: View {
    let page: ReminderOffer.Page
    let onAccept: () -> Void
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Trace.Colors.red)
                    .accessibilityHidden(true)
                Text(L10n.t(page == .ask ? "offer.title" : "offer.refusedTitle"))
                    .font(Trace.Fonts.serifTitle(28))
                    .foregroundStyle(Trace.Colors.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("offer.view")
                line("folder.fill", L10n.t("offer.case"))
                line("flame.fill", L10n.t("offer.streak"))
                line("sparkles", L10n.t("offer.news"))
                Text(L10n.t(page == .ask ? "offer.promise" : "offer.refusedBody"))
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Trace.Spacing.sheet)
            .padding(.vertical, Trace.Spacing.xxl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) {
                Button(L10n.t(page == .ask ? "offer.accept" : "offer.settings"), action: onAccept)
                    .buttonStyle(CTAButtonStyle(onPaper: true))
                    .accessibilityIdentifier("offer.accept")
                Button(L10n.t("offer.later"), action: onClose)
                    .buttonStyle(TextLinkStyle(onPaper: true))
                    .accessibilityIdentifier("offer.later")
            }
            .padding(.horizontal, Trace.Spacing.l)
            .padding(.top, Trace.Spacing.m)
            .padding(.bottom, Trace.Spacing.s)
            .background(Trace.Colors.paper.ignoresSafeArea(edges: .bottom))
        }
    }

    private func line(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(Trace.Colors.ink)
                .frame(width: 24).accessibilityHidden(true)
            Text(text).font(Trace.Fonts.body).foregroundStyle(Trace.Colors.ink)
        }
    }
}
#endif
