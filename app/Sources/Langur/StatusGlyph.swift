import AppKit
import LangurCore

/// The ball in the menu bar: one color, so the system tints it for a light or dark bar.
/// Every frame is a new picture, so it moves briefly and only on events; at rest it does nothing.
@MainActor
final class StatusGlyph {
    private static let size = 18.0, radius = 7.5
    private weak var button: NSStatusBarButton?
    private var model = BallModel()
    private var link: CADisplayLink?
    private var lastFrame: CFTimeInterval = 0

    init(button: NSStatusBarButton?) {
        self.button = button
        button?.imagePosition = .imageLeading
        draw()
    }

    func languageChanged() {
        play(.spin)
        play(.hop)
    }

    func play(_ action: BallModel.Action, random: (Double, Double) = (0.5, 0.5)) {
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion, let button else { return }
        model.play(action, random: random)
        guard link == nil else { return }
        lastFrame = 0
        let link = button.displayLink(target: self, selector: #selector(frameArrived))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 20, maximum: 30, preferred: 30)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func frameArrived(_ link: CADisplayLink) {
        model.step(lastFrame == 0 ? link.duration : link.timestamp - lastFrame)
        lastFrame = link.timestamp
        draw()
        if model.isSettled {
            link.invalidate()
            self.link = nil
        }
    }

    private func draw() {
        let eyes = model.eyes(lowered: 0, enlarged: 1.2), rise = model.height * 0.22, size = Self.size, radius = Self.radius
        let image = NSImage(size: CGSize(width: size, height: size), flipped: false) { _ in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.translateBy(x: size / 2, y: size / 2 + rise)
            let circle = CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)
            context.fillEllipse(in: circle)
            context.addEllipse(in: circle)
            context.clip()
            // The eyes are holes, a little lower than on the ball: this small they look better near the middle.
            context.setBlendMode(.clear)
            let scale = radius / BallModel.radius
            for case let eye? in eyes {
                context.fillEllipse(in: CGRect(
                    x: (eye.x - eye.halfWidth) * scale + 0.3, y: (eye.y - eye.halfHeight) * scale - 0.7,
                    width: eye.halfWidth * 2 * scale, height: eye.halfHeight * 2 * scale
                ))
            }
            return true
        }
        image.isTemplate = true
        button?.image = image
    }
}
