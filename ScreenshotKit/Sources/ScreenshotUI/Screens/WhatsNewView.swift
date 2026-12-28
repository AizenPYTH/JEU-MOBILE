#if os(iOS)
import SwiftUI
import CaseEngine

/// The news of the installed version. To write again with each version that brings something.
enum News {
    /// The version the page speaks about.
    static let version = "1.4"
    /// The cases it brings, by id.
    static let cases = ["case_010", "case_011", "case_012", "case_013", "case_014"]
}

/// « Quoi de neuf »: a slip on the desk, once after an update (`WhatsNew`).
struct WhatsNewView: View {
    let cases: [CaseFile]
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Trace.Spacing.l) {
                Text(L10n.f("news.kicker", News.version))
                    .fieldLabel(Trace.Colors.red)
                Text(L10n.f("news.title", cases.count))
                    .font(Trace.Fonts.serifTitle(28))
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("news.view")
                VStack(alignment: .leading, spacing: Trace.Spacing.m) {
                    ForEach(cases) { file in line(file) }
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

    /// « N° 010 · C'EST MOI, MAMIE », then its tagline.
    private func line(_ file: CaseFile) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: file.title)
                .font(Trace.Fonts.deskStubTitle)
                .foregroundStyle(Trace.Colors.ink)
            Text(verbatim: file.tagline)
                .font(Trace.Fonts.callout)
                .foregroundStyle(Trace.Colors.ink2)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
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
