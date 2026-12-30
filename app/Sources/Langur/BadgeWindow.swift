import AppKit
import LangurCore

/// Simple mode: only a colored badge with the language code.
@MainActor
final class BadgeWindow: OverlayPanel, PointerOverlay {
    private let badgeView = BadgeView(frame: CGRect(origin: .zero, size: BadgeView.size))

    init() {
        super.init(size: BadgeView.size)
        contentView = badgeView
    }

    func show(_ badge: Badge, slot: Int?) {
        badgeView.badge = badge
        orderFrontRegardless()
    }

    func follow(_ pointer: CGPoint) {
        let origin = BadgePlacement.origin(
            pointer: pointer, size: frame.size, screens: NSScreen.screens.map(\.frame)
        )
        if origin != frame.origin { setFrameOrigin(origin) }
    }
}

final class BadgeView: NSView {
    static let size = CGSize(width: 26, height: 16)
    /// The character's label is opaque: the paws would show through it.
    var opacity: CGFloat = 0.92

    var badge: Badge? {
        didSet { if badge != oldValue { needsDisplay = true } }
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let badge else { return }
        let color = badge.color
        let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 4, yRadius: 4)
        NSColor(srgbRed: color.red, green: color.green, blue: color.blue, alpha: opacity).setFill()
        shape.fill()
        NSColor.white.withAlphaComponent(0.6).setStroke()
        shape.stroke()

        let text = NSAttributedString(string: badge.label, attributes: [
            .font: NSFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: badge.usesDarkText ? NSColor.black : .white,
        ])
        let size = text.size()
        text.draw(at: CGPoint(x: (bounds.width - size.width) / 2, y: (bounds.height - size.height) / 2))
    }
}
