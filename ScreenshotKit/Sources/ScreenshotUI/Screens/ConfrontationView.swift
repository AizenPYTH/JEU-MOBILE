#if os(iOS)
import SwiftUI
import UIKit
import CaseEngine

/// The confrontation (1.1), between « Qui est responsable ? » and the verification: the suspect's
/// large portrait under the lamp of an interview room, their words typed below. Three statements; to
/// each, a piece of the player's own Carnet or nothing. Then « Maintenir » or, once, « Revenir au
/// dossier ». The clock is stopped. The staging is the same for everyone, and nothing on the screen
/// judges an answer: only what the suspect does and says.
struct ConfrontationView: View {
    let session: GameSession

    private enum Beat: Equatable {
        case opening
        case statement
        /// The reaction to the last answer.
        case reaction
        /// Their last words (or the lawyer), and the player's decision.
        case ending
    }

    @State private var beat: Beat
    @State private var typed = false
    @State private var choosing = false
    @Environment(\.dynamicTypeSize) private var typeSize

    init(session: GameSession) {
        self.session = session
        // Resumed after leaving the app: straight to where it was.
        let game = session.game
        _beat = State(initialValue: game.isConfrontationOver ? .ending
                      : (game.confrontation?.answers.isEmpty ?? true) ? .opening : .statement)
    }

    var body: some View {
        let game = session.game
        if let script = game.confrontationScript, let suspect = game.index.suspect(script.suspect) {
            GeometryReader { geo in
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: Trace.Spacing.l) {
                            portrait(suspect, height: geo.size.height * (typeSize.isAccessibilitySize ? 0.36 : 0.5))
                            exchange(game, script: script, suspect: suspect)
                                .padding(.horizontal, Trace.Spacing.xl)
                                .padding(.bottom, Trace.Spacing.xl)
                        }
                        .id("top")
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .onChange(of: beatID(game)) { _, _ in proxy.scrollTo("top", anchor: .top) }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { footer(game) }
            .background(DeepDeskBackdrop())
            .sheet(isPresented: $choosing) {
                PiecePicker(session: session, title: L10n.t("confront.choose"), pieces: game.notebook,
                            identifier: "confront.piece") { piece in
                    choosing = false
                    answer(piece)
                } onCancel: {
                    choosing = false
                }
                .presentationDetents([.medium, .large])
                .presentationBackground(Trace.Colors.paper)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("confront.view")
        }
    }

    // MARK: The room

    /// The large portrait, lit from above and lost in the dark of the room.
    private func portrait(_ suspect: Suspect, height: CGFloat) -> some View {
        let contact = session.game.contact(suspect.contact)
        let name = session.game.name(of: suspect.contact)
        return Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                GeometryReader { geo in
                    PortraitOrInitials(image: ArtLibrary.portrait(case: session.caseFile.number, contact: contact),
                                       initials: contact?.initials ?? IDPhoto.initials(of: name),
                                       width: geo.size.width, height: geo.size.height)
                }
            }
            .overlay {
                RadialGradient(colors: [.clear, Trace.Colors.bgDeep.opacity(0.75)],
                               center: .init(x: 0.5, y: 0.35), startRadius: height * 0.3, endRadius: height * 0.95)
            }
            .mask {
                LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.62),
                                       .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
            }
            .clipped()
            .accessibilityElement()
            .accessibilityLabel(Text(name))
            .accessibilityAddTraits(.isImage)
    }

    private func exchange(_ game: Investigation, script: Confrontation, suspect: Suspect) -> some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label(game, script: script))
                    .fieldLabel(Trace.Colors.redOnDesk)
                    .accessibilityIdentifier("confront.step")
                Text(game.name(of: suspect.contact))
                    .font(Trace.Fonts.nameLarge)
                    .foregroundStyle(Trace.Colors.ivory)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if beat == .opening {
                Text(L10n.t(game.isTimed ? "confront.explain" : "confront.explainCalm"))
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ivoryMid)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("confront.explain")
            }
            if beat == .reaction, let piece = game.confrontation?.answers.last?.piece {
                slip(piece, game: game)
            }
            if let reply = reply(game, script: script) {
                SpokenReply(reply: reply, speaker: game.name(of: suspect.contact), done: $typed)
                    .id(beatID(game))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The piece the player laid on the table.
    private func slip(_ ref: ItemRef, game: Investigation) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(PieceFormat.caption(ref, in: game)).font(Trace.Fonts.pieceNumber)
            Text(PieceFormat.preview(ref, in: game))
                .font(Trace.Fonts.callout)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Trace.Colors.ink)
        .padding(Trace.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PaperCardBackground(shadow: Trace.Shadow.slip))
        .tilt(ref.description, range: 1)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("confront.slip")
    }

    private func label(_ game: Investigation, script: Confrontation) -> String {
        let answered = game.confrontation?.answers.count ?? 0
        switch beat {
        case .opening, .ending: return L10n.t("confront.title")
        case .statement: return L10n.f("confront.statement", answered + 1, script.statements.count)
        case .reaction: return L10n.f("confront.statement", answered, script.statements.count)
        }
    }

    private func reply(_ game: Investigation, script: Confrontation) -> ConfrontationReply? {
        switch beat {
        case .opening: return script.opening
        case .statement: return game.openStatement?.statement
        case .reaction:
            guard let last = game.confrontation?.answers.last,
                  let statement = script.statements.first(where: { $0.id == last.statement }) else { return nil }
            switch game.isRight(last) {
            case .some(true): return statement.reaction
            case .some(false): return statement.otherwise
            case .none: return statement.unchallenged
            }
        case .ending: return game.hasAskedForLawyer ? script.lawyer : script.closing
        }
    }

    private func beatID(_ game: Investigation) -> String { "\(beat)-\(game.confrontation?.answers.count ?? 0)" }

    // MARK: Actions

    private func footer(_ game: Investigation) -> some View {
        VStack(spacing: 2) {
            switch beat {
            case .opening, .reaction:
                Button(L10n.t("confront.continue")) { advance() }
                    .buttonStyle(CTAButtonStyle())
                    .accessibilityIdentifier("confront.continue")
            case .statement:
                Button(L10n.t("confront.lay")) { choosing = true }
                    .buttonStyle(CTAButtonStyle())
                    .disabled(game.notebook.isEmpty)
                    .accessibilityIdentifier("confront.lay")
                Button(L10n.t("confront.pass")) { answer(nil) }
                    .buttonStyle(TextLinkStyle())
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("confront.pass")
            case .ending:
                Button(L10n.t("confront.maintain")) { session.maintainAccusation() }
                    .buttonStyle(CTAButtonStyle())
                    .accessibilityIdentifier("confront.maintain")
                if game.canReturnToFile {
                    Button(TimeText.with("confront.return", plain: "confront.returnCalm", left: session.timeLeft)) { session.returnToFile() }
                        .buttonStyle(TextLinkStyle())
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("confront.return")
                }
            }
            if beat == .statement && game.notebook.isEmpty {
                Text(L10n.t("confront.empty"))
                    .font(Trace.Fonts.caption)
                    .foregroundStyle(Trace.Colors.ivory2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Trace.Spacing.l)
        .padding(.vertical, Trace.Spacing.m)
        .background(Trace.Colors.bar.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Trace.Colors.line).frame(height: 1) }
    }

    /// « Continuer »: the first touch shows the whole reply, the next one goes on.
    private func advance() {
        guard typed else { typed = true; return }
        show(beat == .reaction && session.game.isConfrontationOver ? .ending : .statement)
    }

    private func answer(_ piece: ItemRef?) {
        guard session.answerStatement(with: piece) else { return }
        show(.reaction)
    }

    private func show(_ next: Beat) {
        typed = false
        beat = next
    }
}

/// A gesture in italics, then the words typed one by one (a touch shows them all; at once with
/// reduced motion or VoiceOver). A light vibration as they start to speak.
private struct SpokenReply: View {
    let reply: ConfrontationReply
    let speaker: String
    @Binding var done: Bool
    @State private var count = 0
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false

    var body: some View {
        let shown = done ? reply.text.count : count
        VStack(alignment: .leading, spacing: Trace.Spacing.s) {
            Text(reply.gesture)
                .font(Trace.Fonts.gesture)
                .foregroundStyle(Trace.Colors.ivoryMid)
                .fixedSize(horizontal: false, vertical: true)
            // The rest is laid out but clear: the text never reflows while it is typed.
            (Text(String(reply.text.prefix(shown))).foregroundStyle(Trace.Colors.ivory)
                + Text(String(reply.text.dropFirst(shown))).foregroundStyle(Color.clear))
                .font(Trace.Fonts.quote)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture { done = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(reply.gesture + " " + speaker + L10n.colon + reply.text))
        .accessibilityIdentifier("confront.reply")
        .task {
            Haptics.light()
            if voiceOver {
                UIAccessibility.post(notification: .announcement, argument: reply.gesture + " " + reply.text)
            }
            if systemReduceMotion || appReduceMotion || voiceOver || UITestHooks.isTesting { done = true }
            while !done && count < reply.text.count {
                try? await Task.sleep(for: .seconds(Trace.Motion.typewriterCharacter))
                guard !Task.isCancelled else { return }
                count += 1
            }
            done = true
        }
    }
}

extension ConfrontationOutcome {
    /// AVEUX COMPLETS, AVEUX PARTIELS, SILENCE.
    var stamp: String {
        switch self {
        case .full: L10n.t("confront.full")
        case .partial: L10n.t("confront.partial")
        case .silent: L10n.t("confront.silent")
        }
    }
}
#endif
