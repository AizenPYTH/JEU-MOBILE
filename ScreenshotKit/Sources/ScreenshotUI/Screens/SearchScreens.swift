#if os(iOS)
import SwiftUI
import UIKit
import CaseEngine

// AVIS DE RECHERCHE (« Disparus »): a missing person, a plan of the town, a few traces to ask for. The
// Bureau's folder (the sectors and their levels), the search itself, its result, and « Alerte express ».

extension SearchPlace.Kind {
    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .station: "tram.fill"
        case .shop: "bag.fill"
        case .park: "tree.fill"
        case .school: "graduationcap.fill"
        case .sport: "figure.run"
        case .culture: "building.columns.fill"
        case .water: "water.waves"
        case .work: "briefcase.fill"
        case .snack: "cup.and.saucer.fill"
        case .night: "moon.fill"
        case .care: "cross.case.fill"
        case .worship: "bell.fill"
        case .parking: "car.fill"
        case .farm: "leaf.fill"
        }
    }
}

extension SearchTrace.Kind {
    var symbol: String {
        switch self {
        case .antenna: "antenna.radiowaves.left.and.right"
        case .card: "creditcard.fill"
        case .camera: "video.fill"
        case .ticket: "ticket.fill"
        case .badge: "key.fill"
        case .message: "text.bubble.fill"
        case .photo: "photo.fill"
        case .bike: "bicycle"
        case .web: "globe"
        case .meter: "bolt.fill"
        case .call: "phone.fill"
        case .witness: "person.wave.2.fill"
        case .relative: "person.2.fill"
        }
    }
}

/// Up to three stars, drawn and said.
struct SearchStars: View {
    let count: Int
    var size: CGFloat = 13
    var color: Color = Trace.Colors.red
    var empty: Color = Trace.Colors.ink.opacity(0.3)

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<SearchPlay.maxStars, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .font(.system(size: size, weight: .semibold))
                    .foregroundStyle(index < count ? color : empty)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(L10n.f("search.a11y.stars", count)))
    }
}

/// The missing person: the photo if there is one, else the initials.
struct SearchPortrait: View {
    let level: SearchLevel
    var width: CGFloat = 84

    var body: some View {
        PhotoPrint(border: 5) {
            PortraitOrInitials(image: ArtLibrary.image("search_\(level.id)"), initials: initials, width: width, height: width * 1.22)
        }
        .overlay(alignment: .top) { Staple().offset(y: -4) }
        .tilt(level.id)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: level.name))
        .accessibilityAddTraits(.isImage)
    }

    private var initials: String {
        level.name.split(separator: " ").filter { $0.first?.isUppercase == true }.suffix(2).compactMap(\.first).map(String.init).joined()
    }
}

// MARK: - The Bureau's folder

struct SearchFolder: View {
    let catalog: SearchCatalog
    let progress: SearchProgress
    let onOpen: (SearchLevel) -> Void
    let onExpress: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Three searches first: the game's own rules are learnt there.
    static let expressAfter = 3
    private var expressOpen: Bool { progress.stars.count >= Self.expressAfter }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let level = progress.next(in: catalog) {
                current(level)
            } else {
                Text(L10n.t("search.allDone"))
                    .font(Trace.Fonts.nameLarge)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            express
            ForEach(catalog.sectors, id: \.self) { sector in
                sectorBlock(sector)
            }
        }
        .folderBody()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("search.folder")
    }

    private func current(_ level: SearchLevel) -> some View {
        let resumed = progress.current?.levelID == level.id && progress.current?.isOver == false
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return VStack(alignment: .leading, spacing: 18) {
            layout {
                SearchPortrait(level: level)
                    .padding(.top, 4)
                VStack(alignment: .leading, spacing: 5) {
                    Text(L10n.f("search.kicker", SearchStore.number(of: level))).fieldLabel(Trace.Colors.red)
                    Text(verbatim: level.name)
                        .font(Trace.Fonts.nameLarge)
                        .foregroundStyle(Trace.Colors.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(L10n.f("search.age", level.age))
                        .font(Trace.Fonts.data)
                        .foregroundStyle(Trace.Colors.ink2)
                    Text(verbatim: level.lastSeen)
                        .font(Trace.Fonts.callout)
                        .foregroundStyle(Trace.Colors.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paper(Trace.Colors.paperCard)
            Text(L10n.t("search.pitch"))
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(L10n.t(resumed ? "search.resume" : "search.start")) { onOpen(level) }
                .buttonStyle(CTAButtonStyle(kind: .primary, onPaper: true))
                .accessibilityIdentifier("search.start")
        }
    }

    private var express: some View {
        Button(action: onExpress) {
            HStack(spacing: 12) {
                Image(systemName: expressOpen ? "bolt.fill" : "lock.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(expressOpen ? Trace.Colors.red : Trace.Colors.ink2)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.t("express.title"))
                        .font(Trace.Fonts.deskStubTitle)
                        .foregroundStyle(Trace.Colors.ink)
                    Text(expressLine)
                        .font(Trace.Fonts.callout)
                        .foregroundStyle(Trace.Colors.ink2)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                if expressOpen {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Trace.Colors.ink2)
                        .accessibilityHidden(true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: Trace.Height.hit, alignment: .leading)
            .paper()
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .disabled(!expressOpen)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("search.express")
    }

    private var expressLine: String {
        guard expressOpen else { return L10n.f("express.locked", Self.expressAfter - progress.stars.count) }
        return progress.expressBest > 0 ? L10n.f("express.best", progress.expressBest) : L10n.t("express.pitch")
    }

    private func sectorBlock(_ sector: Int) -> some View {
        let levels = catalog.sector(sector)
        let open = progress.isOpen(sector: sector, in: catalog)
        let stars = levels.compactMap { progress.stars[$0.id] }.reduce(0, +)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(L10n.t("search.sector.\(sector)"))
                    .font(Trace.Fonts.personName)
                    .foregroundStyle(Trace.Colors.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Text(verbatim: "★ \(stars)/\(levels.count * SearchPlay.maxStars)")
                    .font(Trace.Fonts.data)
                    .foregroundStyle(Trace.Colors.ink)
                    .accessibilityLabel(Text(L10n.f("search.a11y.sectorStars", stars, levels.count * SearchPlay.maxStars)))
            }
            if open {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: typeSize.isAccessibilitySize ? 2 : 3), spacing: 8) {
                    ForEach(levels) { chip($0) }
                }
            } else {
                let missing = SearchProgress.starsNeeded(for: sector, in: catalog) - progress.totalStars
                Label(L10n.f("search.sectorLocked", missing), systemImage: "lock.fill")
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.inkMid)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 4)
    }

    private func chip(_ level: SearchLevel) -> some View {
        let open = progress.isOpen(level, in: catalog)
        let stars = progress.stars[level.id]
        return Button { onOpen(level) } label: {
            VStack(spacing: 4) {
                Text(verbatim: level.name.split(separator: " ").first.map(String.init) ?? level.name)
                    .font(Trace.Fonts.deskStubTitle)
                    .foregroundStyle(Trace.Colors.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if !open {
                    Image(systemName: "lock.fill").font(.system(size: 13)).foregroundStyle(Trace.Colors.ink2)
                } else {
                    SearchStars(count: stars ?? 0)
                }
            }
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 58)
            .paper(Trace.Colors.paperCard)
            .opacity(open ? 1 : 0.6)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .disabled(!open)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: level.name + ", " + (open ? L10n.f("search.a11y.stars", stars ?? 0) : L10n.t("search.a11y.locked"))))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("search.level.\(level.id)")
    }
}

// MARK: - The plan

/// The plan of the town on paper: streets, river, railway, the zones of the traces, and one mark per place.
struct SearchMap: View {
    struct Mark: Identifiable {
        let id: String
        let name: String
        let symbol: String
        let x: Double
        let y: Double
        var state: State = .open
        enum State { case open, struck, searched, found }
    }

    let marks: [Mark]
    var river: [SearchPoint] = []
    var rail: [SearchPoint] = []
    var zones: [SearchTrace.Zone] = []
    let seed: String
    let selected: String?
    let onSelect: (String) -> Void

    /// Taller than wide: the names under the marks have room on the narrowest iPhone.
    static let ratio: CGFloat = 1.16

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                Canvas { context, size in draw(context, size) }
                    .accessibilityHidden(true)
                ForEach(marks) { mark in
                    markView(mark)
                        .position(x: mark.x * size.width, y: mark.y * size.height)
                }
            }
        }
        .aspectRatio(1 / Self.ratio, contentMode: .fit)
        .background(Trace.Colors.paperCard)
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Trace.Colors.ink.opacity(0.35), lineWidth: 1))
        .shadow(color: Trace.Shadow.slip.color, radius: Trace.Shadow.slip.radius, y: Trace.Shadow.slip.y)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(L10n.t("search.map")))
    }

    private func markView(_ mark: Mark) -> some View {
        let isSelected = selected == mark.id
        let out = mark.state == .struck || mark.state == .searched
        return Button { onSelect(mark.id) } label: {
            VStack(spacing: 2) {
                Image(systemName: mark.symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isSelected || mark.state == .found ? Trace.Colors.paperCard : Trace.Colors.ink)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(mark.state == .found ? Trace.Colors.green : isSelected ? Trace.Colors.red : Trace.Colors.label))
                    .overlay(Circle().strokeBorder(Trace.Colors.ink, lineWidth: 1.5))
                    .overlay { if out { StrikeMark() } }
                Text(verbatim: mark.name)
                    .font(.custom(Trace.FontName.sansSemibold, size: 11, relativeTo: .caption2))
                    .strikethrough(out, color: Trace.Colors.red)
                    .foregroundStyle(Trace.Colors.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .frame(width: 88)
                    .padding(.horizontal, 1)
                    .background(Trace.Colors.paperCard.opacity(0.82).blur(radius: 2))
            }
            .opacity(out ? 0.55 : 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: mark.name + (out ? ", " + L10n.t("search.a11y.struck") : "")))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("search.place.\(mark.id)")
    }

    private struct StrikeMark: View {
        var body: some View {
            Path { path in
                path.move(to: CGPoint(x: 2, y: 2)); path.addLine(to: CGPoint(x: 34, y: 34))
                path.move(to: CGPoint(x: 34, y: 2)); path.addLine(to: CGPoint(x: 2, y: 34))
            }
            .stroke(Trace.Colors.red, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: 36, height: 36)
        }
    }

    // MARK: Drawing

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        func at(_ p: SearchPoint) -> CGPoint { CGPoint(x: p.x * size.width, y: p.y * size.height) }
        // Streets: the same for a level every time.
        var random = SeededRandom(seed: seed)
        var streets = Path()
        for _ in 0..<7 {
            let y = random.next(in: 0.05...0.95), tilt = random.next(in: -0.07...0.07)
            streets.move(to: CGPoint(x: 0, y: y * size.height))
            streets.addLine(to: CGPoint(x: size.width, y: (y + tilt) * size.height))
        }
        for _ in 0..<6 {
            let x = random.next(in: 0.05...0.95), tilt = random.next(in: -0.09...0.09)
            streets.move(to: CGPoint(x: x * size.width, y: 0))
            streets.addLine(to: CGPoint(x: (x + tilt) * size.width, y: size.height))
        }
        context.stroke(streets, with: .color(Trace.Colors.ink.opacity(0.10)), lineWidth: 5)
        context.stroke(streets, with: .color(Trace.Colors.paperCard), lineWidth: 3)
        if river.count > 1 {
            context.stroke(Self.smooth(river.map(at)), with: .color(Color(hex: 0x8FA9B8, opacity: 0.75)),
                           style: StrokeStyle(lineWidth: 20, lineCap: .round))
        }
        if rail.count > 1 {
            let path = Self.smooth(rail.map(at))
            context.stroke(path, with: .color(Trace.Colors.ink.opacity(0.6)), lineWidth: 4)
            context.stroke(path, with: .color(Trace.Colors.paperCard), style: StrokeStyle(lineWidth: 2.4, dash: [7, 7]))
        }
        for zone in zones {
            // Radii are fractions of the width in both directions of the data: an ellipse on the plan.
            let rect = CGRect(x: (zone.x - zone.r) * size.width, y: (zone.y - zone.r) * size.height,
                              width: zone.r * 2 * size.width, height: zone.r * 2 * size.height)
            context.fill(Path(ellipseIn: rect), with: .color(Trace.Colors.red.opacity(0.10)))
            context.stroke(Path(ellipseIn: rect), with: .color(Trace.Colors.red.opacity(0.8)), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        }
    }

    private static func smooth(_ points: [CGPoint]) -> Path {
        var path = Path()
        path.move(to: points[0])
        for (a, b) in zip(points, points.dropFirst()) {
            let middle = (a.x + b.x) / 2
            // Steep segments bend the other way, or the river would double back.
            if abs(b.x - a.x) >= abs(b.y - a.y) {
                path.addCurve(to: b, control1: CGPoint(x: middle, y: a.y), control2: CGPoint(x: middle, y: b.y))
            } else {
                let half = (a.y + b.y) / 2
                path.addCurve(to: b, control1: CGPoint(x: a.x, y: half), control2: CGPoint(x: b.x, y: half))
            }
        }
        return path
    }
}

// MARK: - The search

struct SearchView: View {
    let level: SearchLevel
    let number: Int
    /// The level that follows, once this one is over.
    let next: (SearchProgress) -> SearchLevel?
    let onNext: (SearchLevel) -> Void
    let onClose: () -> Void

    @State private var play: SearchPlay
    @State private var selected: String?
    @State private var stars: Int?
    @State private var shake = 0
    @State private var askingToSend = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @AccessibilityFocusState private var resultFocused: Bool

    init(level: SearchLevel, number: Int, saved: SearchPlay?, next: @escaping (SearchProgress) -> SearchLevel?,
         onNext: @escaping (SearchLevel) -> Void, onClose: @escaping () -> Void) {
        self.level = level
        self.number = number
        self.next = next
        self.onNext = onNext
        self.onClose = onClose
        _play = State(initialValue: saved ?? SearchPlay(levelID: level.id))
    }

    private var still: Bool { systemReduceMotion || appReduceMotion }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackLink(title: L10n.t("tab.bureau"), identifier: "search.back", action: onClose)
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header.id("top")
                        if play.isOver { result }
                        map
                        if !play.isOver { placeCard.id("place") }
                        traces
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
                .scrollBounceBehavior(.basedOnSize)
                .onChange(of: play.isOver) { _, over in
                    guard over else { return }
                    withAnimation(still ? nil : Trace.Motion.standard) { proxy.scrollTo("top", anchor: .top) }
                    resultFocused = true
                }
            }
        }
        .background(DeskBackdrop())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("search.view")
        .sheet(isPresented: $askingToSend) { sendSheet }
    }

    // MARK: The person

    private var header: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return VStack(alignment: .leading, spacing: 14) {
            layout {
                SearchPortrait(level: level).padding(.top, 4)
                VStack(alignment: .leading, spacing: 5) {
                    Text(L10n.f("search.kicker", number)).fieldLabel(Trace.Colors.red)
                    Text(verbatim: level.name)
                        .font(Trace.Fonts.nameLarge)
                        .foregroundStyle(Trace.Colors.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("search.name")
                    Text(L10n.f("search.age", level.age)).font(Trace.Fonts.data).foregroundStyle(Trace.Colors.ink2)
                    Text(L10n.t("search.lastSeen")).fieldLabel(Trace.Colors.ink2).padding(.top, 4)
                    Text(verbatim: level.lastSeen).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !play.isOver {
                Text(verbatim: level.story)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper()
    }

    // MARK: The plan

    private var map: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !play.isOver {
                Text(tip)
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ivoryMid)
                    .fixedSize(horizontal: false, vertical: true)
            }
            SearchMap(marks: level.places.map(mark), river: level.river ?? [], rail: level.rail ?? [],
                      zones: play.asked.compactMap { id in level.traces.first { $0.id == id }?.zone },
                      seed: level.id, selected: play.isOver ? nil : selected) { id in
                guard !play.isOver else { return }
                Haptics.selection()
                withAnimation(still ? nil : Trace.Motion.standard) { selected = selected == id ? nil : id }
            }
        }
    }

    private var tip: String {
        if level.sector >= 3 { return L10n.t("search.tip.people") }
        return L10n.t(play.asked.isEmpty && play.struck.isEmpty ? "search.tip.start" : "search.tip.strike")
    }

    private func mark(_ place: SearchPlace) -> SearchMap.Mark {
        var state = SearchMap.Mark.State.open
        if play.isOver, place.id == level.answer {
            state = .found
        } else if play.sent.contains(place.id) {
            state = .searched
        } else if play.struck.contains(place.id) || (play.isOver && place.id != level.answer) {
            state = .struck
        }
        return SearchMap.Mark(id: place.id, name: place.name, symbol: place.kind.symbol, x: place.x, y: place.y, state: state)
    }

    @ViewBuilder
    private var placeCard: some View {
        if let place = level.places.first(where: { $0.id == selected }) {
            let searched = play.sent.contains(place.id)
            let struck = play.struck.contains(place.id)
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Label(place.name, systemImage: place.kind.symbol)
                        .font(Trace.Fonts.headline)
                        .foregroundStyle(Trace.Colors.ink)
                    Text(verbatim: place.note)
                        .font(Trace.Fonts.body)
                        .foregroundStyle(Trace.Colors.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("search.placeNote")
                if searched {
                    Text(L10n.t("search.searched")).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.red)
                } else {
                    buttons(struck: struck, place: place)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paper(Trace.Colors.paperCard)
            .modifier(Shake(animatableData: CGFloat(shake)))
        } else {
            Text(L10n.t("search.choosePlace"))
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ivory)
                .fixedSize(horizontal: false, vertical: true)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .benCard(radius: Trace.Radius.button)
        }
    }

    private func buttons(struck: Bool, place: SearchPlace) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            Button(L10n.t(struck ? "search.unstrike" : "search.strike")) {
                Haptics.light()
                play.toggleStrike(place.id)
                persist()
            }
            .buttonStyle(CTAButtonStyle(kind: .outline, onPaper: true, height: 50))
            .accessibilityIdentifier("search.strike")
            Button(L10n.t("search.send")) { askingToSend = true }
                .buttonStyle(CTAButtonStyle(kind: .primary, onPaper: true, height: 50))
                .disabled(struck)
                .accessibilityIdentifier("search.send")
        }
    }

    private var sendSheet: some View {
        let name = level.places.first { $0.id == selected }?.name ?? ""
        return PaperConfirmSheet(title: L10n.f("search.sendTitle", name),
                                 message: L10n.f("search.sendMessage", play.teamsLeft),
                                 confirm: L10n.t("search.sendConfirm"), confirmID: "search.confirm",
                                 cancel: L10n.t("search.sendCancel"), cancelID: "search.cancel",
                                 onConfirm: { askingToSend = false; send() },
                                 onCancel: { askingToSend = false })
            .presentationDetents([.medium, .large])
            .presentationCornerRadius(Trace.Radius.sheet)
            .presentationBackground(Trace.Colors.paper)
    }

    private func send() {
        guard let selected, play.send(to: selected, in: level) else { return }
        if play.isOver {
            var progress = SearchStore.load()
            stars = progress.record(play, level: level, date: .now)
            SearchStore.save(progress)
            AudioDirector.shared.play(.stamp)
            if play.found { Haptics.success() } else { Haptics.warning() }
        } else {
            persist()
            Haptics.warning()
            withAnimation(still ? nil : .default) { shake += 1 }
            AccessibilityNotification.Announcement(L10n.t("search.wrong")).post()
        }
    }

    private func persist() {
        var progress = SearchStore.load()
        progress.current = play
        SearchStore.save(progress)
    }

    // MARK: The traces

    private var traces: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(L10n.t(play.isOver ? "search.why" : "search.traces"))
                    .fieldLabel(Trace.Colors.ivory2)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if !play.isOver {
                    Text(L10n.f("search.tracesLeft", play.tracesLeft(in: level)))
                        .font(Trace.Fonts.data)
                        .foregroundStyle(Trace.Colors.ivory)
                        .accessibilityIdentifier("search.tracesLeft")
                }
            }
            if play.sent.count == 1, !play.isOver {
                Text(L10n.t("search.wrong"))
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ivory)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("search.wrong")
            }
            ForEach(play.isOver ? level.traces.filter { !$0.rulesOut.isEmpty } : level.traces) { trace in
                row(trace)
            }
        }
    }

    @ViewBuilder
    private func row(_ trace: SearchTrace) -> some View {
        let asked = play.asked.contains(trace.id)
        if asked || play.isOver {
            VStack(alignment: .leading, spacing: 6) {
                Label(trace.source, systemImage: trace.kind.symbol)
                    .font(Trace.Fonts.caption)
                    .foregroundStyle(Trace.Colors.ink2)
                Text(verbatim: trace.text)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                if play.isOver {
                    Text(verbatim: (trace.mistaken == true ? "✕ " : "→ ") + trace.why)
                        .font(Trace.Fonts.callout)
                        .foregroundStyle(trace.mistaken == true ? Trace.Colors.red : Trace.Colors.green)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paper(Trace.Colors.paperCard)
            .transition(.opacity)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("search.asked.\(trace.id)")
        } else {
            let left = play.tracesLeft(in: level) > 0
            Button {
                withAnimation(still ? .easeOut(duration: 0.2) : Trace.Motion.standard) { _ = play.ask(trace.id, in: level) }
                persist()
                AudioDirector.shared.play(.paper, volume: 0.6)
                AccessibilityNotification.Announcement(trace.text).post()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: trace.kind.symbol)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Trace.Colors.kraft)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    Text(verbatim: trace.source)
                        .font(Trace.Fonts.body)
                        .foregroundStyle(Trace.Colors.ivory)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 6)
                    if left {
                        Text(L10n.t("search.ask"))
                            .font(Trace.Fonts.data)
                            .foregroundStyle(Trace.Colors.kraft)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: Trace.Height.row, alignment: .leading)
                .benCard(radius: Trace.Radius.button)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableStyle())
            .disabled(!left)
            .opacity(left ? 1 : 0.5)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("search.trace.\(trace.id)")
        }
    }

    // MARK: The result

    private var result: some View {
        VStack(alignment: .leading, spacing: 14) {
            StampMark(text: L10n.t(play.found ? "search.stamp.found" : "search.stamp.late"),
                      color: play.found ? Trace.Colors.green : Trace.Colors.ink2, size: 16, angle: -2)
                .accessibilityIdentifier("search.result")
                .accessibilityFocused($resultFocused)
            if let stars {
                SearchStars(count: stars, size: 26)
                    .accessibilityIdentifier("search.stars")
                Text(starsLine(stars))
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(verbatim: level.ending)
                .font(Trace.Fonts.quote)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("search.ending")
            if let following = next(SearchStore.load()), following.id != level.id {
                Button(L10n.f("search.next", following.name)) { onNext(following) }
                    .buttonStyle(CTAButtonStyle(kind: .primary, onPaper: true))
                    .accessibilityIdentifier("search.next")
            }
            Button(L10n.t("search.again")) { restart() }
                .buttonStyle(CTAButtonStyle(kind: .outline, onPaper: true))
                .accessibilityIdentifier("search.again")
            if play.found {
                ShareButton(content: shareContent, style: CTAButtonStyle(kind: .outline, onPaper: true), identifier: "search.share")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .paper()
    }

    private func starsLine(_ stars: Int) -> String {
        switch stars {
        case 3: L10n.t("search.stars.3")
        case 2: L10n.t("search.stars.2")
        case 1: L10n.t("search.stars.1")
        default: L10n.t("search.stars.0")
        }
    }

    private func restart() {
        withAnimation(still ? nil : Trace.Motion.standard) {
            play = SearchPlay(levelID: level.id)
            stars = nil
            selected = nil
        }
        persist()
    }

    private var shareContent: ShareContent {
        let earned = stars ?? 0
        let mark = String(repeating: "★", count: earned) + String(repeating: "☆", count: SearchPlay.maxStars - earned)
        return ShareContent(kicker: L10n.f("search.kicker", number), title: level.name, stamp: L10n.t("search.stamp.found"), solved: true,
                            mark: "\(earned)/\(SearchPlay.maxStars)", lines: [L10n.f("search.share.traces", play.asked.count)],
                            question: L10n.t("search.share.question"),
                            message: [L10n.f("search.share.title", number, mark), L10n.t("search.share.question")].joined(separator: "\n"))
    }
}

// MARK: - Alerte express

extension ExpressTemplate {
    var title: String { L10n.t("express.place.\(rawValue)") }

    var symbol: String {
        switch self {
        case .library: "books.vertical.fill"
        case .cinema: "film.fill"
        case .station: "tram.fill"
        case .pool: "figure.pool.swim"
        case .garden: "tree.fill"
        case .stadium: "sportscourt.fill"
        case .cafe: "cup.and.saucer.fill"
        case .museum: "building.columns.fill"
        case .market: "basket.fill"
        case .church: "bell.fill"
        case .skatepark: "figure.skating"
        case .laundry: "washer.fill"
        case .bowling: "figure.bowling"
        case .quay: "water.waves"
        case .gym: "dumbbell.fill"
        case .gallery: "photo.artframe"
        }
    }
}

/// Searches one after the other, against the clock (or without it, for who investigates « Tranquille »).
struct ExpressView: View {
    let onClose: () -> Void

    private enum Phase { case ready, playing, over }

    @State private var phase = Phase.ready
    @State private var seed = UInt64.random(in: .min ... .max)
    @State private var number = 1
    @State private var round = ExpressGenerator.round(1, seed: 1)
    @State private var selected: Int?
    @State private var left: Double = 0
    @State private var best = SearchStore.load().expressBest
    @State private var isRecord = false
    @State private var timedOut = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false

    private var still: Bool { systemReduceMotion || appReduceMotion }
    private var timed: Bool { Preferences.pace != .calm }
    private var score: Int { number - 1 }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackLink(title: L10n.t("tab.bureau"), identifier: "express.back", action: onClose)
                Spacer(minLength: 8)
                if phase == .playing, timed {
                    Text(verbatim: PhoneFormat.countdown(max(0, left)))
                        .font(Trace.Fonts.dataLarge)
                        .foregroundStyle(left <= 10 ? Trace.Colors.redOnDesk : Trace.Colors.ivory)
                        .monospacedDigit()
                        .accessibilityIdentifier("express.time")
                }
            }
            .padding(.horizontal, 16)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    switch phase {
                    case .ready: rules
                    case .playing: game
                    case .over: ending
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(DeskBackdrop())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("express.view")
        .task(id: "\(phase)-\(number)-\(scenePhase == .active)") { await count() }
    }

    /// The clock stops when the game is not in front.
    private func count() async {
        guard phase == .playing, timed, scenePhase == .active else { return }
        while left > 0 {
            try? await Task.sleep(for: .milliseconds(200))
            guard !Task.isCancelled else { return }
            left -= 0.2
        }
        timedOut = true
        finish()
    }

    private var rules: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L10n.t("express.title"))
                .font(Trace.Fonts.title)
                .foregroundStyle(Trace.Colors.ink)
                .accessibilityAddTraits(.isHeader)
            Text(L10n.t("express.rules"))
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
            if best > 0 {
                LeaderLine(label: L10n.t("express.record"), value: "\(best)")
            }
            Button(L10n.t("express.start"), action: start)
                .buttonStyle(CTAButtonStyle(kind: .primary, onPaper: true))
                .accessibilityIdentifier("express.start")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper()
    }

    private var game: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L10n.f("express.round", number))
                .font(Trace.Fonts.title)
                .foregroundStyle(Trace.Colors.ivory)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("express.round")
            VStack(alignment: .leading, spacing: 8) {
                ForEach(round.traces) { trace in
                    Text(verbatim: "· " + text(of: trace))
                        .font(Trace.Fonts.body)
                        .foregroundStyle(Trace.Colors.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paper(Trace.Colors.paperCard)
            map
            if let selected, let place = round.places.first(where: { $0.id == selected }) {
                Button(L10n.f("express.send", place.template.title)) { answer(place) }
                    .buttonStyle(CTAButtonStyle())
                    .accessibilityIdentifier("express.send")
            } else {
                Text(L10n.t("express.choose"))
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ivory2)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
        }
    }

    private var map: some View {
        SearchMap(marks: round.places.map { place in
            var state = SearchMap.Mark.State.open
            if phase == .over { state = place.id == round.answer ? .found : place.id == selected ? .searched : .struck }
            return .init(id: "\(place.id)", name: place.template.title, symbol: place.template.symbol, x: place.x, y: place.y, state: state)
        },
        river: [.init(x: 0, y: ExpressGenerator.river), .init(x: 1, y: ExpressGenerator.river)],
        rail: [.init(x: ExpressGenerator.tram, y: 0), .init(x: ExpressGenerator.tram, y: 1)],
        seed: "\(seed)-\(number)", selected: phase == .over ? nil : selected.map(String.init)) { id in
            guard phase == .playing else { return }
            Haptics.selection()
            selected = Int(id)
        }
    }

    private var ending: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 12) {
                StampMark(text: L10n.t(isRecord ? "express.newRecord" : "express.over"),
                          color: isRecord ? Trace.Colors.green : Trace.Colors.ink2, size: 16, angle: -2)
                    .accessibilityIdentifier("express.result")
                Text(L10n.f("express.score", score))
                    .font(Trace.Fonts.title)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
                LeaderLine(label: L10n.t("express.record"), value: "\(best)")
                Text(L10n.f(timedOut ? "express.timedOut" : "express.wasAt", round.places.first { $0.id == round.answer }?.template.title ?? ""))
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(round.traces) { trace in
                    Text(verbatim: "→ " + text(of: trace))
                        .font(Trace.Fonts.callout)
                        .foregroundStyle(Trace.Colors.green)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(L10n.t("express.again"), action: start)
                    .buttonStyle(CTAButtonStyle(kind: .primary, onPaper: true))
                    .accessibilityIdentifier("express.again")
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .paper()
            map
        }
    }

    /// « L'alerte la situe au nord du fleuve. »
    private func text(of trace: ExpressRound.Trace) -> String {
        L10n.t("express.trace.\(trace.fact.rawValue).\(trace.holds ? "yes" : "no").\(trace.wording)")
    }

    private func start() {
        seed = UInt64.random(in: .min ... .max)
        timedOut = false
        isRecord = false
        open(1)
        phase = .playing
    }

    private func open(_ number: Int) {
        self.number = number
        round = ExpressGenerator.round(number, seed: seed)
        selected = nil
        left = Double(round.seconds) * (Preferences.relaxedTime ? Preferences.relaxedTimeFactor : 1)
    }

    private func answer(_ place: ExpressRound.Place) {
        guard phase == .playing else { return }
        if place.id == round.answer {
            Haptics.success()
            AudioDirector.shared.play(.paper, volume: 0.7)
            withAnimation(still ? nil : Trace.Motion.standard) { open(number + 1) }
            AccessibilityNotification.Announcement(L10n.f("express.round", number)).post()
        } else {
            finish()
        }
    }

    private func finish() {
        guard phase == .playing else { return }
        var progress = SearchStore.load()
        isRecord = score > progress.expressBest
        progress.expressBest = max(progress.expressBest, score)
        progress.expressGames += 1
        SearchStore.save(progress)
        best = progress.expressBest
        AudioDirector.shared.play(.stamp)
        if isRecord { Haptics.success() } else { Haptics.warning() }
        withAnimation(still ? nil : Trace.Motion.standard) { phase = .over }
    }
}
#endif
