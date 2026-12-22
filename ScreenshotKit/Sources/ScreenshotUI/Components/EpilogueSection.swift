#if os(iOS)
import SwiftUI
import CaseEngine

/// « ET APRÈS ? » on the report: Lacaze's last words, then the messages and press cuttings of the
/// days that follow, one under the other. Nothing to touch, nothing to win.
struct EpilogueSection: View {
    let epilogue: Epilogue
    let ending: Epilogue.Ending
    let caseID: String

    var body: some View {
        let words = epilogue.lacaze(ending)
        VStack(alignment: .leading, spacing: Trace.Spacing.l) {
            Text(L10n.t("epilogue.title"))
                .fieldLabel(Trace.Colors.ink2)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("result.epilogue")
            BriefingNote(caseID: words.audio ?? caseID, briefing: words)
            ForEach(Array(epilogue[ending].enumerated()), id: \.offset) { _, item in
                switch item.kind {
                case .message: message(item)
                case .press: press(item)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func message(_ item: Epilogue.Item) -> some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.xs) {
            Text(item.from)
                .font(Trace.Fonts.caption)
                .foregroundStyle(Trace.Colors.ink2)
            Text(item.text)
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.leading, Trace.Spacing.m)
        .overlay(alignment: .leading) { Rectangle().fill(Trace.Colors.ink.opacity(0.35)).frame(width: 2) }
        .accessibilityElement(children: .combine)
    }

    private func press(_ item: Epilogue.Item) -> some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.xs) {
            Text(item.from.uppercased())
                .font(Trace.Fonts.data)
                .foregroundStyle(Trace.Colors.ink2)
            Text(item.title ?? "")
                .font(Trace.Fonts.name)
                .foregroundStyle(Trace.Colors.ink)
            Text(item.text)
                .font(Trace.Fonts.body)
                .foregroundStyle(Trace.Colors.ink)
                .lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(Trace.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Trace.Colors.paperCard)
        .overlay(Rectangle().strokeBorder(Trace.Colors.ink.opacity(0.25), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}
#endif
