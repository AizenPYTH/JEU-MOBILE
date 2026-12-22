#if os(iOS)
import SwiftUI

/// The studio's logo (docs/brand/akaito_logo_*.svg), in layers so the launch can animate it: the red
/// thread passes over the left stroke of the A and under the right one.
struct StudioLogo: View {
    /// The studio's name: not translated.
    static let name = "Akaito Games"

    var width: CGFloat = 200
    var color: Color = Trace.Colors.ivory
    /// 0…1 — how much of the A is drawn (from its tip down), of the thread is pulled, of the name shows.
    var letter: CGFloat = 1
    var thread: CGFloat = 1
    var title: CGFloat = 1

    var body: some View {
        let height = width * StudioThread.box.height / StudioThread.box.width
        ZStack {
            stroke("akaito_left", height: height)
            StudioThread()
                .trim(from: 0, to: thread)
                .stroke(Trace.Colors.studioThread,
                        style: StrokeStyle(lineWidth: 6 * width / StudioThread.box.width, lineCap: .round))
                .opacity(thread > 0 ? 1 : 0)
            stroke("akaito_right", height: height)
            layer("akaito_name").opacity(title)
        }
        .frame(width: width, height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: Self.name))
        .accessibilityAddTraits(.isImage)
    }

    private func stroke(_ name: String, height: CGFloat) -> some View {
        layer(name)
            .mask(alignment: .top) { Rectangle().frame(height: height * letter) }
    }

    private func layer(_ name: String) -> some View {
        Image(name, bundle: .module)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .foregroundStyle(color)
    }
}

/// The thread's curve, in the logo's own coordinates.
private struct StudioThread: Shape {
    /// The logo's view box.
    static let box = CGRect(x: -20, y: -10, width: 240, height: 290)

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / Self.box.width
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + (x - Self.box.minX) * scale, y: rect.minY + (y - Self.box.minY) * scale)
        }
        var path = Path()
        path.move(to: point(12, 133))
        path.addCurve(to: point(112, 132), control1: point(52, 121), control2: point(80, 140))
        path.addCurve(to: point(190, 128), control1: point(140, 125), control2: point(164, 121))
        return path
    }
}
#endif
