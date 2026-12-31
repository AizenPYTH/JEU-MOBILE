#if os(iOS)
import SwiftUI
import CaseEngine

/// A photo of the seized phone: its picture when there is one (`ArtLibrary.photo`), its caption, date
/// and source. Documents and screenshots are legible text. What a careful look reveals in words
/// stays behind « Analyser ». Without a picture, a symbol stands for the subject.
enum PhotoFormat {
    /// The SF Symbol of a photo's subject. Generic on purpose: it says what kind of picture it is,
    /// never what matters in it.
    static func symbol(_ photo: Photo) -> String {
        switch photo.style {
        case .screenshot: return "iphone"
        case .document: return photo.scene == "receipt" ? "doc.plaintext" : "doc.text"
        case .blurry: return "camera.metering.unknown"
        default: break
        }
        switch photo.scene {
        case "sunset": return "sunset"
        case "sky": return "cloud"
        case "rain": return "cloud.rain"
        case "street_day", "gallery", "office": return "building.2"
        case "street_night", "view": return "building.2"
        case "parking_night": return "parkingsign"
        case "concert", "club": return "music.note"
        case "bar", "terrace": return "wineglass"
        case "party", "gala": return "party.popper"
        case "group", "selfie", "mirror": return "person.2"
        case "climbing": return "figure.climbing"
        case "cat": return "cat"
        case "books": return "books.vertical"
        case "interior_warm": return "house"
        case "bed": return "bed.double"
        case "station", "metro": return "tram"
        case "laptop": return "laptopcomputer"
        case "desk_night": return "lamp.desk"
        case "car": return "car"
        case "road_night": return "road.lanes"
        case "park", "forest": return "tree"
        case "plant": return "leaf"
        case "document": return "doc.text"
        case "receipt": return "doc.plaintext"
        case "screenshot": return "iphone"
        case "beach": return "beach.umbrella"
        case "snow": return "snowflake"
        case "garden_stairs": return "stairs"
        case "villa_morning": return "house"
        case "mountain": return "mountain.2"
        case "bird": return "bird"
        case "boat": return "sailboat"
        case "stage": return "theatermasks"
        default: return "photo"
        }
    }

    /// « Appareil photo », « Capture d'écran », « Reçue de Emma ».
    static func source(_ photo: Photo, in game: Investigation) -> String {
        switch photo.source {
        case .camera: return L10n.t("photos.albumCamera")
        case .screenshot: return L10n.t("photos.sourceScreenshot")
        case .received:
            guard let from = photo.from else { return L10n.t("photos.sourceReceived") }
            return L10n.f("photos.sourceReceivedFrom", game.name(of: from))
        }
    }
}

/// The square symbol tile of a photo (phone colours).
struct PhotoTile: View {
    let photo: Photo
    var size: CGFloat = 44
    @Environment(\.caseNumber) private var caseNumber

    var body: some View {
        let picture = ArtLibrary.photo(case: caseNumber, photo)
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous)
        shape
            .fill(Theme.Colors.bgElevated)
            .overlay {
                if let picture {
                    Image(uiImage: picture).resizable().scaledToFill()
                } else {
                    Image(systemName: PhotoFormat.symbol(photo))
                        .font(.system(size: size * 0.42))
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            .frame(width: size, height: size)
            .clipShape(shape)
            .accessibilityHidden(true)
    }
}

/// The text one can read in a document or a screenshot, line by line.
struct PhotoTextLines: View {
    let lines: [String]
    var limit: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(Array(lines.prefix(limit ?? lines.count).enumerated()), id: \.offset) { index, line in
                Text(line)
                    .font(index == 0 ? Theme.Fonts.dataStrong : Theme.Fonts.data)
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let limit, lines.count > limit {
                Text(verbatim: "…").font(Theme.Fonts.data).foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// One row of the Photos app: symbol · caption · time and source.
struct PhotoRow: View {
    let photo: Photo
    let game: Investigation

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.s4) {
            PhotoTile(photo: photo, size: 72)
            VStack(alignment: .leading, spacing: 2) {
                Text(photo.caption)
                    .font(Theme.Fonts.callout)
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(PhoneFormat.time(photo.takenAt) + " · " + PhotoFormat.source(photo, in: game))
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(Theme.Fonts.caption)
                .foregroundStyle(Theme.Colors.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.s4)
        .padding(.vertical, Theme.Spacing.s3)
        .frame(minHeight: Theme.Size.hit)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// A photo sent in a conversation: a small card in the bubble. Its date is not shown there — the
/// player reads it in Photos, like before.
struct PhotoBubbleCard: View {
    let photo: Photo
    @Environment(\.caseNumber) private var caseNumber

    var body: some View {
        if let picture = ArtLibrary.photo(case: caseNumber, photo) {
            // The exact size of the picture: the bubble hugs it, no empty margin beside it.
            let scale = min(Theme.Size.photoBubble / picture.size.width, Theme.Size.photoBubbleHeight / picture.size.height)
            let size = CGSize(width: picture.size.width * scale, height: picture.size.height * scale)
            Image(uiImage: picture)
                .resizable()
                .scaledToFit()
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                .accessibilityLabel(Text(photo.caption))
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s3) {
            HStack(alignment: .top, spacing: Theme.Spacing.s3) {
                PhotoTile(photo: photo, size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.t("item.photo"))
                        .font(Theme.Fonts.overline)
                        .foregroundStyle(Theme.Colors.textSecondary)
                    Text(photo.caption)
                        .font(Theme.Fonts.callout)
                        .foregroundStyle(Theme.Colors.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let lines = photo.lines, !lines.isEmpty {
                Divider().overlay(Theme.Colors.line2)
                PhotoTextLines(lines: lines, limit: 3)
            }
        }
        .padding(Theme.Spacing.s3)
        .frame(maxWidth: Theme.Size.photoBubble, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous).fill(Theme.Colors.bgBase))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous).strokeBorder(Theme.Colors.line2))
        .accessibilityElement(children: .combine)
    }
}

/// The photo opened in the Photos app: caption, date, source, and the text of a document.
struct PhotoSheet: View {
    let photo: Photo
    let game: Investigation
    @Environment(\.caseNumber) private var caseNumber

    var body: some View {
        let picture = ArtLibrary.photo(case: caseNumber, photo)
        VStack(alignment: .leading, spacing: Theme.Spacing.s4) {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
                    .accessibilityHidden(true)
            }
            HStack(spacing: Theme.Spacing.s4) {
                if picture == nil { PhotoTile(photo: photo, size: 56) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(PhoneFormat.longDayCapitalized(photo.takenAt))
                        .font(Theme.Fonts.headline)
                        .foregroundStyle(Theme.Colors.textPrimary)
                    Text(PhoneFormat.time(photo.takenAt) + " · " + PhotoFormat.source(photo, in: game))
                        .font(Theme.Fonts.callout)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            Text(photo.caption)
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.Colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            if let lines = photo.lines, !lines.isEmpty {
                PhotoTextLines(lines: lines)
                    .padding(Theme.Spacing.s4)
                    .background(RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous).fill(Theme.Colors.bgBase))
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous).strokeBorder(Theme.Colors.line2))
            }
        }
        .padding(picture == nil ? Theme.Spacing.s5 : Theme.Spacing.s3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous).fill(Theme.Colors.bgSurface))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous).strokeBorder(Theme.Colors.line2))
        .accessibilityElement(children: .combine)
    }
}

/// The symbol of a photo on paper (Carnet, filing slip, exhibits), in ink.
struct PhotoStampTile: View {
    let photo: Photo
    var size: CGFloat = 48
    @Environment(\.caseNumber) private var caseNumber

    var body: some View {
        Color.clear
            .frame(width: size, height: size)
            .overlay {
                if let picture = ArtLibrary.photo(case: caseNumber, photo) {
                    Image(uiImage: picture).resizable().scaledToFill()
                } else {
                    Image(systemName: PhotoFormat.symbol(photo))
                        .font(.system(size: size * 0.42))
                        .foregroundStyle(Trace.Colors.ink2)
                }
            }
            .clipped()
            .background(Trace.Colors.paperCardLight)
            .overlay(Rectangle().strokeBorder(Trace.Colors.notebookHairline, lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// A photo laid out on paper: symbol, caption and, in full, the text of a document.
struct PhotoSlip: View {
    let photo: Photo
    var compact = true
    @Environment(\.caseNumber) private var caseNumber

    var body: some View {
        let picture = compact ? nil : ArtLibrary.photo(case: caseNumber, photo)
        VStack(alignment: .leading, spacing: 8) {
            if let picture {
                Image(uiImage: picture).resizable().scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 320)
                    .padding(6)
                    .background(Trace.Colors.photoBorder)
                    .accessibilityHidden(true)
            }
            HStack(alignment: .top, spacing: 10) {
                if picture == nil { PhotoStampTile(photo: photo, size: compact ? 40 : 52) }
                Text(photo.caption)
                    .font(Trace.Fonts.callout)
                    .foregroundStyle(Trace.Colors.ink)
                    .lineLimit(compact ? 3 : nil)
                    .fixedSize(horizontal: false, vertical: !compact)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !compact, let lines = photo.lines, !lines.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        Text(line).font(Trace.Fonts.data).foregroundStyle(Trace.Colors.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(Rectangle().strokeBorder(Trace.Colors.notebookHairline, lineWidth: 1))
            }
        }
    }
}
#endif
