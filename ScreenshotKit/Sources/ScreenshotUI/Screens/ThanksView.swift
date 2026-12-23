#if os(iOS)
import SwiftUI

/// The game's App Store page (its number comes from App Store Connect; the page opens at release).
enum StorePage {
    static let game = URL(string: "https://apps.apple.com/app/id6815301974")
    static let review = URL(string: "https://apps.apple.com/app/id6815301974?action=write-review")
}

/// The game's website: Apple wants the privacy policy and a way to reach us inside the game too.
enum SitePage {
    private static let root = "https://aizenpyth.github.io/JEU-MOBILE/"
    private static var english: Bool { Bundle.module.preferredLocalizations.first?.hasPrefix("en") == true }
    static var privacy: URL? { URL(string: root + (english ? "en/privacy.html" : "confidentialite.html")) }
    static var support: URL? { URL(string: root + (english ? "en/support.html" : "assistance.html")) }
}

/// Every investigation is solved: a short word of thanks, sharing the game and the App Store review.
struct ThanksView: View {
    let solvedCases: Int
    let onDesk: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            letter
                .padding(.horizontal, Trace.Spacing.l)
                .padding(.vertical, Trace.Spacing.xxl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(L10n.t("thanks.desk"), action: onDesk)
                .buttonStyle(CTAButtonStyle())
                .accessibilityIdentifier("thanks.desk")
                .padding(.horizontal, Trace.Spacing.l)
                .padding(.top, Trace.Spacing.m)
                .padding(.bottom, Trace.Spacing.s)
                .background(Trace.Colors.bar.ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { Rectangle().fill(Trace.Colors.line).frame(height: 1) }
        }
        .background(DeskBackdrop())
        .task {
            AudioDirector.shared.play(.paper, volume: 0.7)
            Haptics.success()
        }
    }

    private var letter: some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.l) {
            Text(L10n.t("thanks.kicker"))
                .fieldLabel(Trace.Colors.red)
            Text(L10n.t("thanks.title"))
                .font(Trace.Fonts.serifTitle(28))
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("thanks.view")
            Text(L10n.f("thanks.body", solvedCases))
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let review = StorePage.review {
                Button(L10n.t("thanks.review")) { openURL(review) }
                    .buttonStyle(CTAButtonStyle(kind: .outline, onPaper: true))
                    .accessibilityIdentifier("thanks.review")
            }
            ShareLink(item: shareText) {
                Label(L10n.t("thanks.share"), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(CTAButtonStyle(kind: .outline, onPaper: true))
            .accessibilityIdentifier("thanks.share")
        }
        .padding(.horizontal, Trace.Spacing.sheet)
        .padding(.vertical, Trace.Spacing.xxl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper(Trace.Colors.paper)
    }

    private var shareText: String {
        [L10n.t("thanks.shareText"), StorePage.game?.absoluteString].compactMap { $0 }.joined(separator: "\n")
    }
}
#endif
