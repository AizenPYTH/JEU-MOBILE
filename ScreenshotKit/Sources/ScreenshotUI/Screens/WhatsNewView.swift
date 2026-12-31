#if os(iOS)
import SwiftUI
import CaseEngine

/// What each version brought. To add a version: one entry at the top, its lines in the String Catalog.
struct NewsRelease: Identifiable {
    struct Item: Identifiable {
        /// `news.<version>.<id>.title` and `news.<version>.<id>.body` in the String Catalog.
        let id: String
        let symbol: String
    }

    let version: String
    let items: [Item]
    /// The cases it brings, by id.
    let cases: ClosedRange<Int>
    var id: String { version }
    var key: String { "news." + version.replacingOccurrences(of: ".", with: "_") }
}

enum News {
    /// The most recent first.
    static let releases = [
        NewsRelease(version: "2.0", items: [
            .init(id: "search", symbol: "mappin.and.ellipse"), .init(id: "cases", symbol: "folder.fill"),
            .init(id: "alibi", symbol: "clock.badge.checkmark.fill"), .init(id: "daily", symbol: "calendar"),
            .init(id: "career", symbol: "rosette"), .init(id: "desk", symbol: "lamp.desk.fill"),
        ], cases: 15...24),
        NewsRelease(version: "1.4", items: [.init(id: "cases", symbol: "folder.fill")], cases: 10...14),
    ]
    /// The version the page speaks about.
    static var version: String { releases[0].version }
    /// The cases of the last version, by number.
    static var cases: ClosedRange<Int> { releases[0].cases }
}

/// « Quoi de neuf »: shown once after an update (`WhatsNew`), and again whenever the player opens it from the
/// Bureau or the settings.
struct WhatsNewView: View {
    let cases: [CaseFile]
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Trace.Spacing.xxl) {
                ForEach(News.releases) { release in
                    section(release, isLast: release.id == News.version)
                }
                Text(L10n.t("news.update"))
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Trace.Spacing.sheet)
            .padding(.vertical, Trace.Spacing.xxl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(L10n.t("news.close"), action: onClose)
                .buttonStyle(CTAButtonStyle(onPaper: true))
                .accessibilityIdentifier("news.close")
                .padding(.horizontal, Trace.Spacing.l)
                .padding(.vertical, Trace.Spacing.m)
                .background(Trace.Colors.paper.ignoresSafeArea(edges: .bottom))
        }
    }

    private func section(_ release: NewsRelease, isLast: Bool) -> some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.l) {
            Text(L10n.f("news.kicker", release.version)).fieldLabel(Trace.Colors.red)
            Text(L10n.t(release.key + ".title"))
                .font(Trace.Fonts.serifTitle(isLast ? 28 : 22))
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(isLast ? "news.view" : "news.\(release.id)")
            ForEach(release.items) { item in
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: item.symbol)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Trace.Colors.red)
                        .frame(width: 26)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(L10n.t("\(release.key).\(item.id).title")).font(Trace.Fonts.deskStubTitle).foregroundStyle(Trace.Colors.ink)
                        Text(L10n.t("\(release.key).\(item.id).body")).font(Trace.Fonts.callout).foregroundStyle(Trace.Colors.ink2)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                if item.id == "cases" { titles(release) }
            }
        }
    }

    /// The titles of the new cases, one under the other.
    private func titles(_ release: NewsRelease) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(cases.filter { $0.isMainInvestigation && release.cases.contains($0.number) }) { file in
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: file.title).font(Trace.Fonts.data).foregroundStyle(Trace.Colors.ink)
                    Text(verbatim: file.tagline).font(Trace.Fonts.caption).foregroundStyle(Trace.Colors.ink2)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper(Trace.Colors.paperCard)
    }
}

/// « Quoi de neuf » on the Bureau: one line that opens the page.
struct NewsRow: View {
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 12) {
                Image(systemName: "sparkles").font(.system(size: 16, weight: .semibold)).foregroundStyle(Trace.Colors.kraft).accessibilityHidden(true)
                Text(L10n.f("news.row", News.version))
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ivory)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 6)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Trace.Colors.ivory2).accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: Trace.Height.row, alignment: .leading)
            .benCard(radius: Trace.Radius.button)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("home.news")
    }
}

/// « Mise à jour disponible »: one slip under the Bureau's greeting, to the game's App Store page.
struct UpdateSlip: View {
    let version: AppVersion
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let page = StorePage.game {
            Button { openURL(page) } label: {
                HStack(alignment: .center, spacing: Trace.Spacing.m) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Trace.Colors.red)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.t("update.title"))
                            .font(Trace.Fonts.deskStubTitle)
                            .foregroundStyle(Trace.Colors.ink)
                        Text(L10n.f("update.body", version.description))
                            .font(Trace.Fonts.callout)
                            .foregroundStyle(Trace.Colors.ink2)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Trace.Colors.ink2)
                        .accessibilityHidden(true)
                }
                .padding(Trace.Spacing.m)
                .frame(maxWidth: .infinity, minHeight: Trace.Height.hit, alignment: .leading)
                .paper(Trace.Colors.paper)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("home.update")
        }
    }
}
#endif
