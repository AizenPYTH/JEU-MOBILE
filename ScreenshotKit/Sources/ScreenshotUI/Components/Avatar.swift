#if os(iOS)
import SwiftUI
import CaseEngine

/// Phone avatar: the contact's informal photo (`avatar_<NNN>_<contactId>`) when delivered, otherwise
/// initials on a disc tinted by the contact's hue. Never the case file portrait: that one is paper.
struct Avatar: View {
    let contact: Contact?
    var size: CGFloat = Theme.Size.avatarM
    @Environment(\.caseNumber) private var caseNumber

    var body: some View {
        if let photo = ArtLibrary.avatar(case: caseNumber, contact: contact) {
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Theme.Colors.line2, lineWidth: 1))
                .accessibilityHidden(true)
        } else {
            initials
        }
    }

    @ViewBuilder
    private var initials: some View {
        let colors = contact.map { Theme.avatarColor(hue: $0.avatarHue) }
        Circle()
            .fill(colors.map { LinearGradient(colors: [$0.top, $0.bottom], startPoint: .top, endPoint: .bottom) }
                  ?? LinearGradient(colors: [Theme.Colors.bgElevated, Theme.Colors.bgElevated], startPoint: .top, endPoint: .bottom))
            .overlay(Circle().strokeBorder(Theme.Colors.line2, lineWidth: 1))
            .overlay(
                Text(contact?.initials ?? "?")
                    .font(Theme.font(Theme.FontName.semibold, size * 0.36))
                    .foregroundStyle(colors == nil ? Theme.Colors.textSecondary : Theme.Colors.textOnLight)
            )
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Group conversation: the member count in a disc.
struct GroupAvatar: View {
    let count: Int
    var size: CGFloat = Theme.Size.avatarM

    var body: some View {
        Circle()
            .fill(Theme.Colors.bgElevated)
            .overlay(Circle().strokeBorder(Theme.Colors.line2, lineWidth: 1))
            .overlay(Text("\(count)").font(Theme.font(Theme.FontName.mono, size * 0.32)).foregroundStyle(Theme.Colors.textSecondary))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

#endif
