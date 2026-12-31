import AppKit
import LangurCore

/// The ball and its label, drawn with layers. A display link runs only while something moves.
@MainActor
final class BallView: NSView {
    static let labelSize = CGSize(width: 27, height: 17)
    /// Center of the label, seen from the center of the ball.
    var labelPlace: CGPoint { CGPoint(x: 19 * labelDistance, y: -9 * labelDistance) }
    private var labelDistance: Double { outfit?.orbitScale ?? 1 }

    private var model = BallModel()
    private var link: CADisplayLink?
    private var lastFrame: CFTimeInterval = 0
    private var lastSwitch: CFTimeInterval = 0
    private let clock: IdleClock?
    private let scale: CGFloat

    /// Everything is a child of `stage`, whose zero point is the ball's place at the pointer.
    private let stage = CALayer()
    /// Stays upright when the ball rolls: the zero point is the bottom of the ball.
    private let figure = CALayer()
    private let rim = CAShapeLayer()
    /// Clips its children to the circle.
    private let body = CAGradientLayer()
    private let gloss = CAShapeLayer()
    private let eyes = [CAShapeLayer(), CAShapeLayer()]
    /// Around the eyes on a flag, so that they stand out on any color.
    private let outlines = [CAShapeLayer(), CAShapeLayer()]
    private let flagLayer = CALayer()
    private let flagShade = CAGradientLayer()
    private var flag: Wardrobe.Flag?
    private let outfit: Wardrobe.Outfit?
    /// Frames of the clothes: a change of the visible part turns them.
    private var clothes: [CALayer] = []
    private let front = CALayer()
    private let showsLabel: Bool
    private let label = CALayer()

    var onPlay: (BallModel.Action, (Double, Double)) -> Void = { _, _ in }
    private var badge: Badge?
    private var previousColors: (light: Badge.RGB, middle: Badge.RGB, dark: Badge.RGB)?

    /// The place of the ball in the view.
    var home = CGPoint.zero { didSet { if home != oldValue { draw() } } }
    /// How far the label is shifted from its place at a screen edge.
    var labelShift = CGPoint.zero { didSet { if labelShift != oldValue { draw() } } }

    init(scale: CGFloat, showsLabel: Bool, movesWhenIdle: Bool, outfit: String? = nil) {
        self.scale = scale
        self.showsLabel = showsLabel
        self.outfit = outfit.flatMap { Wardrobe.shared.clothes[$0] }
        clock = movesWhenIdle ? IdleClock() : nil
        super.init(frame: .zero)
        wantsLayer = true
        layer?.masksToBounds = false
        build()
        clock?.onStep = { [weak self] in self?.perform($0) }
        setAccessibilityElement(false)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }

    private static var reducesMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    private func build() {
        let radius = BallModel.radius, circle = CGRect(x: -radius, y: 0, width: radius * 2, height: radius * 2)
        rim.path = CGPath(ellipseIn: circle.insetBy(dx: -1.2, dy: -1.2), transform: nil)
        rim.fillColor = .white
        rim.shadowPath = rim.path
        rim.shadowOpacity = 0.33
        rim.shadowRadius = 2
        rim.shadowOffset = CGSize(width: 0, height: -0.8)

        body.type = .radial
        body.frame = circle
        body.cornerRadius = radius
        body.masksToBounds = true
        body.startPoint = CGPoint(x: 0.32, y: 0.73)
        body.endPoint = CGPoint(x: 0.99, y: 0.06)
        body.locations = [0, 0.62, 1]

        gloss.path = CGPath(ellipseIn: CGRect(x: -4.6, y: -2.2, width: 9.2, height: 4.4), transform: nil)
        gloss.fillColor = CGColor(gray: 1, alpha: 0.33)
        gloss.position = CGPoint(x: radius * 0.7, y: radius * 1.62)
        gloss.setAffineTransform(CGAffineTransform(rotationAngle: 0.5))
        flagLayer.frame = body.bounds
        flagShade.type = .radial
        flagShade.frame = body.bounds
        flagShade.startPoint = CGPoint(x: 0.33, y: 0.74)
        flagShade.endPoint = CGPoint(x: 1.205, y: -0.135)
        flagShade.locations = [0, 0.5, 1]
        flagShade.colors = [CGColor(gray: 1, alpha: 0.25), CGColor(srgbRed: 0.04, green: 0.04, blue: 0.16, alpha: 0),
                            CGColor(srgbRed: 0.04, green: 0.04, blue: 0.16, alpha: 0.5)]
        body.addSublayer(flagLayer)
        body.addSublayer(flagShade)
        body.addSublayer(gloss)
        figure.addSublayer(rim)
        if let outfit {
            model.grip = 0.5
            func add(_ name: String?, to parent: CALayer, x: CGFloat, layer: CALayer = CALayer()) {
                guard let name else { return }
                layer.contents = Wardrobe.shared.image(name)
                layer.frame = CGRect(
                    x: x - outfit.centre[0] / outfit.pxPerPt, y: radius - (outfit.frame[1] - outfit.centre[1]) / outfit.pxPerPt,
                    width: outfit.frame[0] / outfit.pxPerPt, height: outfit.frame[1] / outfit.pxPerPt
                )
                parent.addSublayer(layer)
                clothes.append(layer)
            }
            add(outfit.layers.rim, to: figure, x: 0)
            add(outfit.layers.back, to: figure, x: 0)
            add(outfit.layers.shade, to: body, x: radius)
            figure.addSublayer(body)
            add(outfit.layers.front, to: figure, x: 0, layer: front)
        } else {
            figure.addSublayer(body)
        }
        for eye in outlines + eyes {
            eye.path = CGPath(ellipseIn: CGRect(x: -1, y: -1, width: 2, height: 2), transform: nil)
            body.addSublayer(eye)
        }
        label.bounds = CGRect(origin: .zero, size: CGSize(width: Self.labelSize.width + 6, height: Self.labelSize.height + 6))
        stage.addSublayer(figure)
        stage.addSublayer(label)
        layer?.addSublayer(stage)
    }

    // MARK: Events

    func show(_ badge: Badge) {
        guard badge != self.badge else { return }
        let old = self.badge
        previousColors = (old ?? badge).shades
        self.badge = badge
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        label.contents = Self.picture(of: badge).layerContents(forContentsScale: scale * 3)
        flag = Wardrobe.shared.flag(badge.flag)
        // Enough pixels for the doubled resolution of the screen.
        flagLayer.contents = flag.flatMap { Wardrobe.shared.strip(of: $0, size: Int(BallModel.radius * 4 * max(scale, 1).rounded(.up))) }
        for layer in outlines + [flagLayer, flagShade] { layer.isHidden = flag == nil }
        for layer in outlines { layer.fillColor = flag?.outline }
        let eyeColor = flag?.eye ?? (badge.usesDarkEyes ? CGColor(gray: 0.1, alpha: 1) : .white)
        for eye in eyes { eye.fillColor = eyeColor }
        CATransaction.commit()
        if let old, old.label != badge.label, !Self.reducesMotion {
            let now = CACurrentMediaTime()
            model.isAsleep = false
            model.languageChanged(elapsed: now - lastSwitch)
            lastSwitch = now
            run()
            clock?.start()
        }
        draw()
    }

    /// The pointer moved by this much on the screen.
    func pointerMoved(dx: CGFloat, dy: CGFloat) {
        clock?.stop()
        model.isAsleep = false
        guard !Self.reducesMotion else { return model.reset() }
        model.pointerMoved(dx: dx / scale, dy: dy / scale)
        run()
    }

    func rest() {
        if !Self.reducesMotion { clock?.start() }
    }

    func play(_ action: BallModel.Action) {
        guard !Self.reducesMotion else { return }
        let random = (Double.random(in: 0..<1), Double.random(in: 0..<1))
        model.play(action, random: random)
        onPlay(action, random)
        run()
    }

    func stop() {
        clock?.stop()
        link?.invalidate()
        link = nil
        model.reset()
    }

    private func perform(_ step: IdleSchedule.Step) {
        switch step {
        case .sleep: model.isAsleep = true
        case .dream: model.breathe()
        case .action:
            let action = [.blink, .blink, .glance, .glance, .glance, .spin, .hop].randomElement() ?? BallModel.Action.blink
            IdleClock.log("idle \(action.rawValue)")
            return play(action)
        }
        IdleClock.log("idle \(step)")
        run()
    }

    // MARK: Frames

    var isMoving: Bool { link != nil }

    private func run() {
        guard link == nil, window != nil else { return }
        lastFrame = 0
        let link = displayLink(target: self, selector: #selector(frameArrived))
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

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { stop() }
    }

    private func draw() {
        guard let badge else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        stage.position = home
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        figure.position = CGPoint(x: model.x, y: model.y - BallModel.radius + model.height)
        figure.setAffineTransform(CGAffineTransform(scaleX: 1 + model.squash, y: 1 - model.squash))

        let new = badge.shades, old = previousColors ?? new, mix = model.colorMix
        body.colors = [old.light.mixed(with: new.light, mix), old.middle.mixed(with: new.middle, mix), old.dark.mixed(with: new.dark, mix)]
            .map(\.cgColor)
        let places = model.eyes(lowered: outfit?.eyePitch ?? 0, enlarged: outfit?.eyeScale ?? 1)
        for (index, eye) in places.enumerated() {
            for (layer, extra) in [(eyes[index], 0), (outlines[index], 0.35)] {
                layer.isHidden = eye == nil || (extra > 0 && flag == nil)
                guard let eye else { continue }
                layer.position = CGPoint(x: BallModel.radius + eye.x, y: BallModel.radius + eye.y)
                layer.setAffineTransform(CGAffineTransform(scaleX: eye.halfWidth + extra, y: eye.halfHeight + extra))
            }
        }
        if flag != nil {
            let part = 1 / Double(BallPaint.frames)
            flagLayer.contentsRect = CGRect(x: Double(BallPaint.frame(turn: model.turned)) * part, y: 0, width: part, height: 1)
        }
        if let outfit {
            let frame = BallPaint.index(model.turned, of: outfit.frames, in: 2 * .pi)
            let part = CGSize(width: 1 / Double(outfit.columns), height: 1 / Double(outfit.rows))
            // The frames go from the top row down, layer coordinates go up.
            let column = frame % outfit.columns, row = outfit.rows - 1 - frame / outfit.columns
            let visible = CGRect(x: Double(column) * part.width, y: Double(row) * part.height, width: part.width, height: part.height)
            for layer in clothes { layer.contentsRect = visible }
            front.setAffineTransform(CGAffineTransform(translationX: 0, y: model.raised * outfit.frontShiftPerPitch * BallModel.radius))
        }
        // A flag replaces the label, but at a screen edge the ball itself goes off screen.
        label.isHidden = !showsLabel || (flag != nil && labelShift == .zero)

        var place = CGPoint(
            x: labelPlace.x + model.x + labelShift.x / scale, y: labelPlace.y + model.y + labelShift.y / scale
        )
        let orbit = model.orbit
        place.x += (orbit?.dx ?? 0) * labelDistance
        place.y += (orbit?.dy ?? 0) * labelDistance
        label.position = place
        label.zPosition = (orbit?.depth ?? 1) < 0 ? -1 : 1
        label.setAffineTransform(CGAffineTransform(scaleX: orbit?.scale ?? 1, y: orbit?.scale ?? 1))
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    /// A white capsule with a colored one inside, and 3 points around for the shadow.
    private static func picture(of badge: Badge) -> NSImage {
        let color = badge.colored(badge.shades.dark)
        return NSImage(size: CGSize(width: labelSize.width + 6, height: labelSize.height + 6), flipped: false) { bounds in
            let frame = bounds.insetBy(dx: 3, dy: 3)
            NSGraphicsContext.saveGraphicsState()
            let shadow = NSShadow()
            shadow.shadowColor = NSColor(white: 0, alpha: 0.27)
            shadow.shadowBlurRadius = 2
            shadow.shadowOffset = CGSize(width: 0, height: -0.7)
            shadow.set()
            NSColor.white.setFill()
            NSBezierPath(roundedRect: frame, xRadius: frame.height / 2, yRadius: frame.height / 2).fill()
            NSGraphicsContext.restoreGraphicsState()
            let inner = frame.insetBy(dx: 1.2, dy: 1.2)
            NSColor(cgColor: color.color.cgColor)?.setFill()
            NSBezierPath(roundedRect: inner, xRadius: inner.height / 2, yRadius: inner.height / 2).fill()
            let text = NSAttributedString(string: badge.label, attributes: [
                .font: NSFont.systemFont(ofSize: 10.5, weight: .bold),
                .foregroundColor: color.usesDarkText ? NSColor.black : .white,
            ])
            let size = text.size()
            text.draw(at: CGPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2))
            return true
        }
    }
}

extension Badge.RGB {
    var cgColor: CGColor { CGColor(srgbRed: red, green: green, blue: blue, alpha: 1) }
}
