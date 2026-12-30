import AppKit
import LangurCore

/// The character at the pointer: pose by layout, swing by mouse movement.
@MainActor
final class CharacterWindow: OverlayPanel, PointerOverlay {
    /// Margin around the canvas, so the window edge does not clip the swing.
    private static let margin: CGFloat = 40
    private static let stopDelay = 0.05

    let rig: CharacterRig
    private let margin: CGFloat
    /// Label position below the canvas when no screen edge is in the way.
    private let labelHome: CGRect
    private let scale: CGFloat
    /// The character with its label. At a screen edge it shifts inside the window; the window itself never crosses the edge.
    private let view = NSView()
    private let canvas: CGSize
    private let grip: CGPoint
    private let label = BadgeView(frame: CGRect(origin: .zero, size: BadgeView.size))
    private var slot: Int?
    private var isShown = false
    private var swing = SwingModel()
    private var last: (point: CGPoint, time: CFTimeInterval)?
    private var stop: DispatchWorkItem?
    private var idle: IdleController?
    private var pointerScale = CharacterWindow.systemPointerScale()

    init(file: CharacterFile, scale: CGFloat, showsLabel: Bool, movesWhenIdle: Bool) {
        rig = CharacterRig(file: file)
        margin = Self.margin * scale
        self.scale = scale
        canvas = CGSize(width: file.manifest.size[0] * scale, height: file.manifest.size[1] * scale)
        grip = CGPoint(x: file.manifest.grip[0] * scale, y: file.manifest.grip[1] * scale)
        let labelSize = CGSize(width: BadgeView.size.width * scale, height: BadgeView.size.height * scale)
        labelHome = CGRect(
            x: margin + (canvas.width - labelSize.width) / 2, y: margin - labelSize.height - scale,
            width: labelSize.width, height: labelSize.height
        )
        super.init(size: CGSize(width: canvas.width + margin * 2, height: canvas.height + margin * 2))

        let container = NSView(frame: CGRect(origin: .zero, size: frame.size))
        container.wantsLayer = true
        view.frame = container.frame
        view.wantsLayer = true
        view.layer?.masksToBounds = false
        container.addSubview(view)
        // Scale has its own layer: `root` is used for the swing.
        let stage = CALayer()
        stage.position = CGPoint(x: margin + grip.x, y: margin + grip.y)
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        stage.addSublayer(rig.root)
        view.layer?.addSublayer(stage)
        label.isHidden = !showsLabel
        label.opacity = 1
        label.frame = labelHome
        label.bounds = CGRect(origin: .zero, size: BadgeView.size)
        view.addSubview(label)
        contentView = container
        if movesWhenIdle { idle = IdleController(rig: rig, behavior: file.manifest.idle, showsLabel: showsLabel) }
    }

    override func close() {
        stop?.cancel()
        idle?.wake()
        idle = nil
        super.close()
    }

    /// Pointer size from the Accessibility settings: 1 is normal, 4 is the largest.
    private static func systemPointerScale() -> CGFloat {
        let value = CFPreferencesCopyAppValue("mouseDriverCursorSize" as CFString, "com.apple.universalaccess" as CFString)
        return min(max((value as? NSNumber).map { CGFloat($0.doubleValue) } ?? 1, 1), 4)
    }

    private func startIdle() {
        if !reducesMotion { idle?.rest() }
    }

    private var reducesMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    func show(_ badge: Badge, slot: Int?) {
        let isNew = label.badge != badge || self.slot != slot
        if let old = label.badge, old != badge, !reducesMotion { pulseLabel() }
        label.badge = badge
        if isNew {
            rig.setPose(slot: slot, animated: isShown && !reducesMotion)
            self.slot = slot
            isShown = true
            if !reducesMotion { idle?.languageChanged() }
        }
        orderFrontRegardless()
    }

    /// The label grows for a moment: at rest it alone shows the language.
    private func pulseLabel() {
        let center = CGPoint(x: label.bounds.midX, y: label.bounds.midY)
        let animation = CAKeyframeAnimation(keyPath: "transform")
        animation.values = [1, 1.3, 0.95, 1].map { scale in
            var matrix = CATransform3DMakeTranslation(center.x, center.y, 0)
            matrix = CATransform3DScale(matrix, scale, scale, 1)
            return NSValue(caTransform3D: CATransform3DTranslate(matrix, -center.x, -center.y, 0))
        }
        animation.duration = 0.35
        label.layer?.add(animation, forKey: "pulse")
    }

    func follow(_ pointer: CGPoint) {
        let screens = NSScreen.screens.map(\.frame)
        let place = BadgePlacement.characterOrigin(pointer: pointer, grip: grip, pointerScale: pointerScale)
        let wanted = CGPoint(x: place.x - margin, y: place.y - margin)
        let origin = BadgePlacement.windowOrigin(wanted, size: frame.size, pointer: pointer, screens: screens)
        let shift = CGPoint(x: wanted.x - origin.x, y: wanted.y - origin.y)
        if shift != view.frame.origin { view.setFrameOrigin(shift) }
        if origin != frame.origin { setFrameOrigin(origin) }

        let home = CGPoint(x: wanted.x + labelHome.minX, y: wanted.y + labelHome.minY)
        let pinned = BadgePlacement.labelOrigin(
            home, size: labelHome.size, pointer: pointer, pointerScale: pointerScale, screens: screens
        )
        let lift = CGPoint(x: pinned.x - home.x, y: pinned.y - home.y)
        let labelPlace = CGPoint(x: labelHome.minX + lift.x, y: labelHome.minY + lift.y)
        if labelPlace != label.frame.origin { label.setFrameOrigin(labelPlace) }
        // Poses on the label move together with it.
        rig.perchOffset = CGPoint(x: lift.x / scale, y: lift.y / scale)

        let now = CACurrentMediaTime()
        defer { last = (pointer, now) }
        guard let last, pointer != last.point else { return }
        idle?.wake()
        guard !reducesMotion else { return }
        if stop == nil { swing = SwingModel(amount: rig.visibleSwing) }
        swing.move(dx: pointer.x - last.point.x, dt: now - last.time)
        rig.setSwing(swing.amount)

        stop?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.stop = nil
            self?.rig.settle()
            self?.pointerScale = Self.systemPointerScale()
            self?.startIdle()
        }
        stop = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.stopDelay, execute: work)
    }
}
