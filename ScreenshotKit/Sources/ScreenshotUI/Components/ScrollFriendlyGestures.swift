#if os(iOS)
import SwiftUI
import UIKit

// A SwiftUI LongPressGesture attached to an element inside a ScrollView wins the touch: a drag that
// starts on a photo, a contact or a message no longer scrolls the page (only the empty margins did).
// UIKit recognizers take part in UIKit's own arbitration with the scroll view's pan, so the phone's
// long press uses them: through SwiftUI on iOS 18+, through a marker view on iOS 17 (seen on an
// iPhone Xs with iOS 17.5).

/// A long press that reports the finger going down / up (for the paper ring) and fires once
/// recognised. Fails beyond `allowableMovement`, so the scroll view takes over a drag.
@available(iOS 18.0, *)
struct PressRecognizer: UIGestureRecognizerRepresentable {
    let minimumDuration: TimeInterval
    let maximumDistance: CGFloat
    let onPressing: (Bool) -> Void
    let onRecognized: () -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> SimultaneousDelegate { SimultaneousDelegate() }

    func makeUIGestureRecognizer(context: Context) -> TouchReportingLongPress {
        let recognizer = TouchReportingLongPress()
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesBegan = false
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: TouchReportingLongPress, context: Context) {
        recognizer.minimumPressDuration = minimumDuration
        recognizer.allowableMovement = maximumDistance
        recognizer.onPressing = onPressing
    }

    func handleUIGestureRecognizerAction(_ recognizer: TouchReportingLongPress, context: Context) {
        if recognizer.state == .began { onRecognized() }
    }
}

/// The same press on iOS 17: an invisible view behind the element puts the recognizer on the scroll view
/// around it, and lets it see only the touches that start on the element.
struct PressMarker: UIViewRepresentable {
    let minimumDuration: TimeInterval
    let maximumDistance: CGFloat
    let onPressing: (Bool) -> Void
    let onRecognized: () -> Void

    func makeUIView(context: Context) -> PressMarkerView { PressMarkerView() }

    func updateUIView(_ view: PressMarkerView, context: Context) {
        view.press.minimumPressDuration = minimumDuration
        view.press.allowableMovement = maximumDistance
        view.press.onPressing = onPressing
        view.onRecognized = onRecognized
    }

    static func dismantleUIView(_ view: PressMarkerView, coordinator: ()) { view.detach() }
}

final class PressMarkerView: UIView, UIGestureRecognizerDelegate {
    let press = TouchReportingLongPress()
    var onRecognized: (() -> Void)?

    init() {
        super.init(frame: .zero)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        press.cancelsTouchesInView = false
        press.delaysTouchesBegan = false
        press.delegate = self
        press.addTarget(self, action: #selector(pressed))
    }

    required init?(coder: NSCoder) { nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        attach()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        attach()
    }

    /// On the nearest scroll view, or on the outermost view when there is none.
    private func attach() {
        guard window != nil else { return detach() }
        var host: UIView?
        var next = superview
        while let view = next, !(view is UIWindow) {
            host = view
            if view is UIScrollView { break }
            next = view.superview
        }
        guard press.view !== host else { return }
        detach()
        host?.addGestureRecognizer(press)
    }

    func detach() { press.view?.removeGestureRecognizer(press) }

    @objc private func pressed() {
        if press.state == .began { onRecognized?() }
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        bounds.contains(touch.location(in: self))
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}

/// Lets the phone's recognizers run alongside the scroll view, buttons and taps.
final class SimultaneousDelegate: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
}

/// A long press that also says when a finger is down on the element and when it is gone
/// (lifted, moved away into a scroll, or recognised and reset).
final class TouchReportingLongPress: UILongPressGestureRecognizer {
    var onPressing: ((Bool) -> Void)?
    private var pressed = false

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        report(true)
    }

    override func reset() {
        super.reset()
        report(false)
    }

    private func report(_ value: Bool) {
        guard value != pressed else { return }
        pressed = value
        onPressing?(value)
    }
}
#endif
