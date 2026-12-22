#if os(iOS)
import SwiftUI
import CaseEngine

/// The very first screen of a new player: one sheet on the desk with one sentence of context, the
/// mission, and one button that opens the phone of case #001. Nothing else: the choice of the
/// investigator, the Bureau, the other modes and the career all come after the first case.
/// From the launch to the phone: one tap.
struct FirstCaseView: View {
    let caseFile: CaseFile
    let durations: [Challenge: Int]
    let onStart: (Challenge) -> Void

    /// Eight minutes unless the player asks for more: the choice never adds a tap.
    @State private var level: Challenge = .detective

    @State private var shown = false
    @State private var started = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage(Preferences.reduceMotionKey) private var appReduceMotion = false

    private var noMotion: Bool { systemReduceMotion || appReduceMotion }

    var body: some View {
        ScrollView {
            VStack(spacing: Trace.Spacing.xxl) {
                LogoText()
                    .padding(.top, Trace.Spacing.xxl)
                sheet
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown || noMotion ? 0 : Trace.Spacing.xl)
            }
            .padding(.horizontal, Trace.Spacing.l)
            .padding(.bottom, Trace.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(L10n.t("first.start")) {
                guard !started else { return }
                started = true
                Haptics.selection()
                VoicePlayer.shared.stop()
                onStart(level)
            }
            .buttonStyle(CTAButtonStyle(kind: .primary))
            .accessibilityIdentifier("first.start")
            .padding(.horizontal, Trace.Spacing.xl)
            .padding(.vertical, Trace.Spacing.s)
        }
        .background(DeskBackdrop())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("first.view")
        .onAppear {
            withAnimation(noMotion ? .easeInOut(duration: 0.2) : Trace.Motion.paper) { shown = true }
        }
    }

    private var sheet: some View {
        let facts = DossierFacts(file: caseFile)
        return VStack(alignment: .leading, spacing: Trace.Spacing.xl) {
            Text(verbatim: CaseFolder.placeLine(facts).uppercased())
                .fieldLabel(Trace.Colors.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Text(caseFile.tagline)
                .font(Trace.Fonts.caseTitle)
                .foregroundStyle(Trace.Colors.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Rectangle()
                .fill(Trace.Colors.ink)
                .frame(height: 1.5)
                .accessibilityHidden(true)
            if let briefing = caseFile.briefing {
                BriefingNote(caseID: caseFile.id, briefing: briefing)
            }
            VStack(alignment: .leading, spacing: Trace.Spacing.s) {
                Text(L10n.t("first.mission"))
                    .fieldLabel(Trace.Colors.red)
                Text(caseFile.objective)
                    .font(Trace.Fonts.body)
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            TimeChoice(durations: durations, selection: $level)
        }
        .padding(.horizontal, Trace.Spacing.sheet)
        .padding(.vertical, Trace.Spacing.xxl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paper(Trace.Colors.paper)
    }
}
#endif
