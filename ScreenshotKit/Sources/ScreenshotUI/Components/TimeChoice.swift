#if os(iOS)
import SwiftUI
import CaseEngine

/// The time of a case in words: « 15:00 », or « Sans chrono ».
@MainActor
enum TimeText {
    static func of(_ level: Challenge, _ seconds: Int) -> String {
        level.isTimed ? PhoneFormat.countdown(Double(seconds)) : L10n.t("time.none")
    }

    /// « Reprendre l'enquête · 06:58 », or « Reprendre l'enquête » alone.
    static func with(_ key: String, plain: String, left: Double?) -> String {
        left.map { L10n.f(key, PhoneFormat.countdown($0)) } ?? L10n.t(plain)
    }

    /// « 15:00 · Enquêteur »: the time a case was played with, on its result.
    static func chosen(_ seconds: Int, _ level: Challenge) -> String {
        of(level, seconds) + " · " + L10n.t("challenge.\(level.rawValue)")
    }
}

/// « VOTRE TEMPS »: no countdown, or the two times open to everyone, on paper, for the screens without the full list
/// of levels (the very first screen, ALIBI). Same story, same evidence: only the clock changes.
struct TimeChoice: View {
    let durations: [Challenge: Int]
    @Binding var selection: Challenge

    var body: some View {
        VStack(alignment: .leading, spacing: Trace.Spacing.s) {
            Text(L10n.t("time.label"))
                .fieldLabel(Trace.Colors.ink2)
                .accessibilityAddTraits(.isHeader)
            PaperSegmented(options: [Challenge.calm, .investigator, .detective].map { level in
                SegmentOption(value: level,
                              label: level.isTimed ? L10n.f("time.minutes", max(1, (durations[level] ?? 0) / 60)) : L10n.t("time.none"),
                              id: "time.\(level.rawValue)")
            }, selection: selection) { selection = $0 }
            Text(L10n.t("time.note"))
                .font(Trace.Fonts.caption)
                .foregroundStyle(Trace.Colors.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// « Comment voulez-vous enquêter ? »: asked once, when the player opens their first phone. Two slips
/// of paper: « Tranquille » (no countdown) and « Défi » (the normal time). The answer is remembered
/// and stays on the case file, where it can be changed.
struct PaceSheet: View {
    /// The normal time of the case, in seconds.
    let seconds: Int
    let onChoose: (Challenge) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(L10n.t("pace.title"))
                    .font(Trace.Fonts.serifTitle(24))
                    .foregroundStyle(Trace.Colors.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                slip(.calm, title: L10n.t("pace.calm"), line: L10n.t("pace.calmLine"), symbol: "cup.and.saucer")
                slip(.detective, title: L10n.t("pace.challenge"),
                     line: L10n.f("pace.challengeLine", max(1, seconds / 60)), symbol: "stopwatch")
                Text(L10n.t("pace.note"))
                    .font(Trace.Fonts.caption)
                    .foregroundStyle(Trace.Colors.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 28)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Trace.Colors.paper.overlay(PaperGrain()).ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationCornerRadius(Trace.Radius.sheet)
        .presentationBackground(Trace.Colors.paper)
        .presentationDragIndicator(.visible)
    }

    private func slip(_ level: Challenge, title: String, line: String, symbol: String) -> some View {
        Button {
            Haptics.selection()
            onChoose(level)
        } label: {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 20))
                    .foregroundStyle(Trace.Colors.ink)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(Trace.Fonts.monoStrong)
                        .foregroundStyle(Trace.Colors.ink)
                    Text(line)
                        .font(Trace.Fonts.callout)
                        .foregroundStyle(Trace.Colors.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PaperCardBackground(shadow: Trace.Shadow.print))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("pace.\(level.rawValue)")
    }
}
#endif
