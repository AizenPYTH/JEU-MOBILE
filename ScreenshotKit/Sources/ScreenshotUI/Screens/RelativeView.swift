#if os(iOS)
import SwiftUI
import CaseEngine

/// The thread with the victim's relative: the player's own exchange, on paper like the rest of the
/// file, never in the seized phone. The relative asks short questions; the player answers with a
/// piece of the Carnet, or leaves the question. Free and never marked.
struct RelativeView: View {
    let session: GameSession
    let relative: Relative
    let onBack: () -> Void
    @State private var choosing = false

    var body: some View {
        let game = session.game
        let lines = game.relativeThread
        VStack(spacing: 0) {
            HStack {
                BackLink(title: L10n.t("carnet.back"), identifier: "relative.close", action: onBack)
                Spacer(minLength: 8)
                BarTimer(remaining: session.remainingSeconds, level: session.timerLevel, paused: session.isPaused)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(PaperCardBackground(shadow: Trace.Shadow.print))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        header
                        ForEach(lines) { line in
                            row(line, game: game).id(line.id)
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onAppear {
                    if let last = lines.last { proxy.scrollTo(last.id, anchor: .bottom) }
                }
                .onChange(of: lines.count) { _, _ in
                    if let last = lines.last { proxy.scrollTo(last.id, anchor: .bottom) }
                    session.relativeRead()
                }
            }
            .paper()
            .padding(.horizontal, 12)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer(game) }
        .background(DeskBackdrop())
        .onAppear { session.relativeRead() }
        .sheet(isPresented: $choosing) {
            PiecePicker(session: session, title: L10n.t("relative.choose"), pieces: Self.pieces(game),
                        identifier: "relative.piece") { piece in
                choosing = false
                session.answerRelative(with: piece)
            } onCancel: {
                choosing = false
            }
            .presentationDetents([.medium, .large])
            .presentationBackground(Trace.Colors.paper)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("relative.view")
    }

    /// The filed pieces not shown yet for the open question.
    private static func pieces(_ game: Investigation) -> [NotebookEntry] {
        guard let question = game.openQuestion else { return [] }
        return game.notebook.filter { !game.relativeAnswers.contains(RelativeAnswer(question: question.id, piece: $0.ref)) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L10n.t("relative.kicker")).fieldLabel(Trace.Colors.ink2)
            Text(relative.name)
                .font(Trace.Fonts.nameLarge)
                .foregroundStyle(Trace.Colors.ink)
                .accessibilityAddTraits(.isHeader)
            Text(relative.relation)
                .font(Trace.Fonts.caption)
                .foregroundStyle(Trace.Colors.ink2)
        }
        .padding(.bottom, 6)
    }

    @ViewBuilder
    private func row(_ line: RelativeLine, game: Investigation) -> some View {
        switch line.content {
        case .text(let text):
            Text(text)
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(12)
                .background(PaperCardBackground(shadow: Trace.Shadow.print))
                .padding(.trailing, 36)
                .accessibilityLabel(Text(relative.name + L10n.colon + text))
        case .piece(let ref):
            VStack(alignment: .leading, spacing: 3) {
                Text(game.pieceNumber(of: ref).map { PieceFormat.title($0) } ?? PieceFormat.kind(ref, in: game))
                    .font(Trace.Fonts.pieceNumber)
                Text(PieceFormat.preview(ref, in: game))
                    .font(Trace.Fonts.callout)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Trace.Colors.ink)
            .padding(12)
            .background(Trace.Colors.kraft)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.leading, 36)
            .accessibilityElement(children: .combine)
        case .skipped:
            Text(L10n.t("relative.skipped"))
                .font(Trace.Fonts.callout)
                .italic()
                .foregroundStyle(Trace.Colors.ink2)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func footer(_ game: Investigation) -> some View {
        VStack(spacing: 2) {
            if game.openQuestion != nil {
                Button(L10n.t("relative.answer")) { choosing = true }
                    .buttonStyle(CTAButtonStyle())
                    .disabled(Self.pieces(game).isEmpty)
                    .accessibilityIdentifier("relative.answer")
                Button(L10n.t("relative.skip")) { session.skipRelativeQuestion() }
                    .buttonStyle(TextLinkStyle())
                    .accessibilityIdentifier("relative.skip")
            }
            Text(L10n.t(game.openQuestion != nil && Self.pieces(game).isEmpty ? "relative.needsPiece" : "relative.optional"))
                .font(Trace.Fonts.caption)
                .foregroundStyle(Trace.Colors.ivory2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Trace.Colors.bar.ignoresSafeArea(edges: .bottom))
    }
}

/// Pieces of the Carnet, to choose the one that answers (the relative, the confrontation).
struct PiecePicker: View {
    let session: GameSession
    let title: String
    let pieces: [NotebookEntry]
    let identifier: String
    let onChoose: (ItemRef) -> Void
    let onCancel: () -> Void

    var body: some View {
        let game = session.game
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(title)
                        .font(Trace.Fonts.nameLarge)
                        .foregroundStyle(Trace.Colors.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 8)
                    Button(L10n.t("relative.cancel"), action: onCancel)
                        .buttonStyle(TextLinkStyle(onPaper: true))
                }
                ForEach(pieces) { entry in
                    Button { onChoose(entry.ref) } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(PieceFormat.caption(entry.ref, in: game))
                                .font(Trace.Fonts.caption)
                                .foregroundStyle(Trace.Colors.ink2)
                            Text(PieceFormat.preview(entry.ref, in: game))
                                .font(Trace.Fonts.callout)
                                .foregroundStyle(Trace.Colors.ink)
                                .lineLimit(3)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .background(PaperCardBackground(shadow: Trace.Shadow.print))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("\(identifier).\(entry.ref)")
                }
            }
            .padding(18)
        }
    }
}

/// The rim's button to the relative's thread, with the number of new messages.
struct RelativeButton: View {
    let name: String
    let unread: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "envelope.fill")
                .font(.system(size: 19))
                .foregroundStyle(Trace.Colors.ink)
                .frame(width: Trace.Height.hit, height: Trace.Height.hit)
                .overlay(alignment: .topTrailing) {
                    if unread > 0 {
                        Text(verbatim: "\(unread)")
                            .font(Trace.Fonts.pieceNumber)
                            // Large text: the count must not hide the envelope.
                            .dynamicTypeSize(...DynamicTypeSize.xLarge)
                            .foregroundStyle(Trace.Colors.ivory)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Capsule().fill(Trace.Colors.red))
                            .offset(x: -1, y: 3)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(unread > 0 ? L10n.f("relative.a11y.unread", name, unread) : L10n.f("relative.a11y.open", name)))
        .accessibilityIdentifier("phone.relative")
    }
}
#endif
