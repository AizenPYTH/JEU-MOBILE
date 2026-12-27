#if os(iOS)
import SwiftUI
import UIKit

/// What a player sends to a friend: a picture (drawn by the app), a few words and the App Store page.
/// Never the culprit, never a clue.
struct ShareContent: Equatable {
    /// « AFFAIRE CLASSÉE », « L'AFFAIRE DU JOUR · N° 12 »
    let kicker: String
    let title: String
    let stamp: String
    let solved: Bool
    /// « 92/100 », « 1/2 »
    let mark: String
    /// The time, the confrontation, the days in a row: one short line each.
    let lines: [String]
    /// « Et vous, qui désigneriez-vous ? »
    let question: String
    /// The words that go with the picture.
    let message: String

    /// The words, then the link to the game.
    @MainActor
    var words: String {
        [message, StorePage.game?.absoluteString].compactMap { $0 }.joined(separator: "\n")
    }
}

/// The picture itself (360 × 450 pt, 1080 × 1350 px): the filed sheet on the desk, and the question.
struct ShareCard: View {
    static let size = CGSize(width: 360, height: 450)
    let content: ShareContent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LogoText()
            sheet
                .padding(.top, 20)
            Spacer(minLength: 16)
            Text(content.question)
                .font(.custom(Trace.FontName.serifSemibold, fixedSize: 25))
                .foregroundStyle(Trace.Colors.ivory)
                .fixedSize(horizontal: false, vertical: true)
            Text(L10n.t("share.where"))
                .font(.custom(Trace.FontName.sansMedium, fixedSize: 13))
                .foregroundStyle(Trace.Colors.ivoryMid)
                .padding(.top, 8)
        }
        .padding(26)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .background(Trace.Colors.desk)
        .clipped()
        .environment(\.dynamicTypeSize, .large)
    }

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(content.kicker)
                .font(.custom(Trace.FontName.monoBold, fixedSize: 11))
                .tracking(1.1)
                .textCase(.uppercase)
                .foregroundStyle(Trace.Colors.red)
            Text(content.title)
                .font(.custom(Trace.FontName.serifSemibold, fixedSize: 27))
                .foregroundStyle(Trace.Colors.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .center) {
                Text(content.mark)
                    .font(.custom(Trace.FontName.serifSemibold, fixedSize: 46))
                    .foregroundStyle(Trace.Colors.ink)
                Spacer(minLength: 8)
                StampMark(text: content.stamp, color: content.solved ? Trace.Colors.red : Trace.Colors.ink2, size: 17)
            }
            Rectangle().fill(Trace.Colors.ink.opacity(0.3)).frame(height: 1)
            ForEach(content.lines, id: \.self) { line in
                Text(line)
                    .font(.custom(Trace.FontName.monoSemibold, fixedSize: 13))
                    .foregroundStyle(Trace.Colors.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper()
    }

    /// The picture as sent.
    @MainActor
    static func render(_ content: ShareContent) -> UIImage? {
        let renderer = ImageRenderer(content: ShareCard(content: content))
        renderer.scale = 3
        renderer.isOpaque = true
        return renderer.uiImage
    }
}

/// « Défier un ami »: shows the picture before anything leaves the phone, then the system's share sheet.
struct ShareButton<Style: ButtonStyle>: View {
    let content: ShareContent
    let style: Style
    let identifier: String
    @State private var open = false

    var body: some View {
        Button { open = true } label: {
            Label(L10n.t("share.button"), systemImage: "square.and.arrow.up")
        }
        .buttonStyle(style)
        .accessibilityIdentifier(identifier)
        .sheet(isPresented: $open) {
            ShareSheet(content: content, onClose: { open = false })
        }
    }
}

private struct ShareSheet: View {
    let content: ShareContent
    let onClose: () -> Void
    @State private var picture: UIImage?

    var body: some View {
        VStack(spacing: 12) {
            ScrollView {
                if let picture {
                    Image(uiImage: picture)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: ShareCard.size.width)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel(Text(content.message))
                        .accessibilityIdentifier("share.card")
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            Group {
                if let picture {
                    let image = Image(uiImage: picture)
                    ShareLink(item: image, message: Text(content.words),
                              preview: SharePreview(content.title, image: image)) { label }
                } else {
                    // The picture could not be drawn: the words and the link still leave.
                    ShareLink(item: content.words) { label }
                }
            }
            .buttonStyle(CTAButtonStyle(onPaper: true))
            .accessibilityIdentifier("share.send")
            Button(L10n.t("a11y.close"), action: onClose)
                .buttonStyle(TextLinkStyle(onPaper: true))
                .accessibilityIdentifier("share.close")
        }
        .padding(.horizontal, 20)
        .padding(.top, 28)
        .padding(.bottom, 8)
        .background(Trace.Colors.paper.overlay(PaperGrain()).ignoresSafeArea())
        .presentationDetents([.large])
        .presentationCornerRadius(Trace.Radius.sheet)
        .presentationBackground(Trace.Colors.paper)
        .presentationDragIndicator(.visible)
        .onAppear { if picture == nil { picture = ShareCard.render(content) } }
    }

    private var label: some View {
        Label(L10n.t("share.send"), systemImage: "square.and.arrow.up")
    }
}
#endif
