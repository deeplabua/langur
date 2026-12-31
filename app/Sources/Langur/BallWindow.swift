import AppKit
import LangurCore

/// The ball at the pointer.
@MainActor
final class BallWindow: OverlayPanel, PointerOverlay {
    /// Room for the ball that lags behind, the jump and the flight of the label.
    private static let reach: CGFloat = 60
    private static let stopDelay = 0.05

    private let ball: BallView
    private let scale: CGFloat
    private var last: CGPoint?
    private var stop: DispatchWorkItem?

    init(scale: CGFloat, showsLabel: Bool, movesWhenIdle: Bool, outfit: String?) {
        self.scale = scale
        ball = BallView(scale: scale, showsLabel: showsLabel, movesWhenIdle: movesWhenIdle, outfit: outfit)
        super.init(size: CGSize(width: Self.reach * 2 * scale, height: Self.reach * 2 * scale))
        contentView = ball
    }

    var isMoving: Bool { ball.isMoving }

    /// Called for every movement at rest: the menu bar icon repeats it.
    var onPlay: (BallModel.Action, (Double, Double)) -> Void {
        get { ball.onPlay }
        set { ball.onPlay = newValue }
    }

    override func close() {
        stop?.cancel()
        ball.stop()
        super.close()
    }

    func show(_ badge: Badge) {
        ball.show(badge)
        orderFrontRegardless()
    }

    func follow(_ pointer: CGPoint) {
        let screens = NSScreen.screens.map(\.frame), pointerScale = PointerSize.current
        let center = BadgePlacement.ballCenter(pointer: pointer, scale: scale, pointerScale: pointerScale)
        let reach = Self.reach * scale
        let origin = BadgePlacement.windowOrigin(
            CGPoint(x: center.x - reach, y: center.y - reach), size: frame.size, pointer: pointer, screens: screens
        )
        if origin != frame.origin { setFrameOrigin(origin) }
        ball.home = CGPoint(x: center.x - origin.x, y: center.y - origin.y)

        let size = CGSize(width: BallView.labelSize.width * scale, height: BallView.labelSize.height * scale)
        let place = CGPoint(
            x: center.x + ball.labelPlace.x * scale - size.width / 2, y: center.y + ball.labelPlace.y * scale - size.height / 2
        )
        let pinned = BadgePlacement.labelOrigin(place, size: size, pointer: pointer, pointerScale: pointerScale, screens: screens)
        ball.labelShift = CGPoint(x: pinned.x - place.x, y: pinned.y - place.y)

        defer { last = pointer }
        guard let last else { return ball.rest() }
        guard pointer != last else { return }
        ball.pointerMoved(dx: pointer.x - last.x, dy: pointer.y - last.y)
        stop?.cancel()
        let work = DispatchWorkItem { [weak self] in
            PointerSize.refresh()
            self?.ball.rest()
        }
        stop = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.stopDelay, execute: work)
    }
}

/// Pointer size from the Accessibility settings: 1 is normal, 4 is the largest.
@MainActor
enum PointerSize {
    private(set) static var current = read()

    static func refresh() { current = read() }

    private static func read() -> CGFloat {
        let value = CFPreferencesCopyAppValue("mouseDriverCursorSize" as CFString, "com.apple.universalaccess" as CFString)
        return min(max((value as? NSNumber).map { CGFloat($0.doubleValue) } ?? 1, 1), 4)
    }
}
