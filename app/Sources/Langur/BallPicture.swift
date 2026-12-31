import LangurCore
import SwiftUI

/// The ball inside the settings window. It rolls over when the mouse enters.
struct BallPicture: NSViewRepresentable {
    let badge: Badge
    let showsLabel: Bool
    let scale: CGFloat
    let isLive: Bool
    var outfit: String?

    func makeNSView(context: Context) -> BallPictureView {
        BallPictureView(ball: BallView(scale: scale, showsLabel: showsLabel, movesWhenIdle: isLive, outfit: outfit), scale: scale, showsLabel: showsLabel)
    }

    func updateNSView(_ view: BallPictureView, context: Context) { view.ball.show(badge) }
    static func dismantleNSView(_ view: BallPictureView, coordinator: ()) { view.ball.stop() }
}

final class BallPictureView: NSView {
    let ball: BallView
    private let offset: CGPoint

    init(ball: BallView, scale: CGFloat, showsLabel: Bool) {
        self.ball = ball
        // The label sticks out to the lower right, so the pair is centered, not the ball.
        offset = showsLabel ? CGPoint(x: -10.7 * scale, y: 3.2 * scale) : .zero
        super.init(frame: .zero)
        addSubview(ball)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        ball.frame = bounds
        ball.home = CGPoint(x: bounds.midX + offset.x, y: bounds.midY + offset.y)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil { ball.rest() }
    }

    // Clicks pass to the button under the picture.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeInKeyWindow], owner: self))
    }

    override func mouseEntered(with event: NSEvent) { ball.play(.spin) }
}
