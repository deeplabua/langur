import AppKit
import LangurCore
import SwiftUI

/// The character inside the settings window: a live preview or a pose picture that comes alive under the mouse.
struct RigPicture: NSViewRepresentable {
    let file: CharacterFile
    var slot: Int?
    var badge: Badge?
    var scale: CGFloat = 1
    var isLive = false

    func makeNSView(context: Context) -> RigView { RigView(file: file, badge: badge, scale: scale, isLive: isLive) }
    func updateNSView(_ view: RigView, context: Context) { view.update(slot: slot, badge: badge) }
    static func dismantleNSView(_ view: RigView, coordinator: ()) { view.stop() }
}

final class RigView: NSView {
    private let rig: CharacterRig
    private let behavior: IdleBehavior?
    private let stage = CALayer()
    private let label = BadgeView(frame: CGRect(origin: .zero, size: BadgeView.size))
    private let canvas: CGSize
    private let scale: CGFloat
    private var idle: IdleController?
    private var slot: Int?
    private var isShown = false

    init(file: CharacterFile, badge: Badge?, scale: CGFloat, isLive: Bool) {
        rig = CharacterRig(file: file)
        behavior = file.manifest.idle
        canvas = CGSize(width: file.manifest.size[0], height: file.manifest.size[1])
        self.scale = scale
        super.init(frame: .zero)
        wantsLayer = true
        rig.root.position = CGPoint(x: file.manifest.grip[0], y: file.manifest.grip[1])
        stage.bounds = CGRect(origin: .zero, size: canvas)
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        stage.addSublayer(rig.root)
        layer?.addSublayer(stage)
        label.isHidden = badge == nil
        label.opacity = 1
        addSubview(label)
        if isLive { idle = IdleController(rig: rig, behavior: behavior, showsLabel: badge != nil) }
        setAccessibilityElement(false)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }

    private var movesAllowed: Bool { !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    func update(slot: Int?, badge: Badge?) {
        label.badge = badge
        guard !isShown || slot != self.slot else { return }
        rig.setPose(slot: slot, animated: isShown && movesAllowed)
        self.slot = slot
        isShown = true
    }

    func stop() { idle?.wake() }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { stop() } else if movesAllowed { idle?.rest() }
    }

    override func layout() {
        super.layout()
        // The label is below the canvas, so with it the character shifts up; without it, slightly down to center the drawing.
        let below: CGFloat = label.isHidden ? -10 : BadgeView.size.height + 1
        let center = CGPoint(x: bounds.midX, y: bounds.midY + below * scale / 2)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        stage.position = center
        CATransaction.commit()
        let size = CGSize(width: BadgeView.size.width * scale, height: BadgeView.size.height * scale)
        label.frame = CGRect(
            x: center.x - size.width / 2, y: center.y - (canvas.height / 2 + 1) * scale - size.height,
            width: size.width, height: size.height
        )
        label.bounds = CGRect(origin: .zero, size: BadgeView.size)
    }

    // Clicks pass to the button under the picture.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeInKeyWindow], owner: self))
    }

    override func mouseEntered(with event: NSEvent) {
        guard movesAllowed else { return }
        if let idle { return idle.wake() }
        if let action = behavior?.pick(pose: rig.poseName, previous: "blink", random: .random(in: 0..<1)) { rig.play(action) }
    }

    override func mouseExited(with event: NSEvent) {
        if movesAllowed { idle?.rest() }
    }
}
