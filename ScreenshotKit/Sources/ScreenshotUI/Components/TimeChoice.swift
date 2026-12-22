#if os(iOS)
import SwiftUI
import CaseEngine

/// « 15:00 · Enquêteur »: the time a case was played with, on its result.
enum TimeText {
    @MainActor
    static func chosen(_ seconds: Int, _ level: Challenge) -> String {
        PhoneFormat.countdown(Double(seconds)) + " · " + L10n.t("challenge.\(level.rawValue)")
    }
}

/// « VOTRE TEMPS »: the two times open to everyone, on paper, for the screens without the full list
/// of levels (the very first screen, ALIBI). Same story, same evidence: only the clock changes.
struct TimeChoice: View {
    let durations: [Challenge: Int]
    @Binding var selection: Challenge

    var body: some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.s) {
            Text(L10n.t("time.label"))
                .fieldLabel(Trace.Colors.ink2)
                .accessibilityAddTraits(.isHeader)
            PaperSegmented(options: [Challenge.detective, .investigator].map { level in
                SegmentOption(value: level, label: L10n.f("time.minutes", max(1, (durations[level] ?? 0) / 60)),
                              id: "time.\(level.rawValue)")
            }, selection: selection) { selection = $0 }
            Text(L10n.t("time.note"))
                .font(Trace.Fonts.caption)
                .foregroundStyle(Trace.Colors.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
#endif
