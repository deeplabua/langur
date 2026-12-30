import AppKit
import LangurCore

/// The character's layer tree. Core Animation runs the animations; once they end there is no work.
@MainActor
final class CharacterRig {
    /// `joint` holds the pose, the nested `sway` holds the swing, so they do not interfere.
    private struct Part {
        let joint = CALayer()
        let sway = CALayer()
        let swing: Double
        let opacity: Double
        /// The part without a parent: the whole character moves with it.
        let isBase: Bool
    }

    let root = CALayer()
    private let manifest: CharacterManifest
    private var parts: [String: Part] = [:]
    private static let swayKey = "sway"

    init(file: CharacterFile) {
        manifest = file.manifest
        let size = CGSize(width: manifest.size[0], height: manifest.size[1])
        root.bounds = CGRect(origin: .zero, size: size)
        root.anchorPoint = CGPoint(x: manifest.grip[0] / size.width, y: manifest.grip[1] / size.height)

        let info = Dictionary(uniqueKeysWithValues: manifest.parts.map { ($0.id, $0) })
        for part in manifest.parts { parts[part.id] = Part(swing: part.swing ?? 0, opacity: part.opacity ?? 1, isBase: part.parent == nil) }
        for part in manifest.parts {
            guard let layers = parts[part.id], let image = file.images[part.id] else { continue }
            let picture = CALayer()
            picture.contents = image.cgImage
            picture.contentsScale = CharacterFile.scale
            picture.minificationFilter = .trilinear
            picture.frame = CGRect(origin: .zero, size: image.size)
            for layer in [layers.joint, layers.sway] {
                layer.bounds = picture.frame
                layer.anchorPoint = CGPoint(x: part.anchor[0], y: part.anchor[1])
            }
            layers.sway.position = CGPoint(x: part.anchor[0] * image.size.width, y: part.anchor[1] * image.size.height)
            layers.sway.addSublayer(picture)
            layers.joint.addSublayer(layers.sway)

            var position = CGPoint(x: part.position[0], y: part.position[1])
            var z = part.z
            if let id = part.parent, let parent = info[id], let parentSize = file.images[id]?.size {
                position.x -= parent.position[0] - parent.anchor[0] * parentSize.width
                position.y -= parent.position[1] - parent.anchor[1] * parentSize.height
                z -= parent.z
                parts[id]?.sway.addSublayer(layers.joint)
            } else {
                root.addSublayer(layers.joint)
            }
            layers.joint.position = position
            layers.joint.zPosition = z
            layers.joint.opacity = Float(layers.opacity)
        }
    }

    // MARK: Pose

    private var slot: Int?
    /// Pose on the label; `nil` means the character hangs on the pointer in the layout pose.
    private(set) var perch: String?
    /// How far the label is shifted from its place at a screen edge.
    var perchOffset = CGPoint.zero
    var poseName: String { perch ?? manifest.poseName(slot: slot) }
    private var pose: [String: CharacterManifest.Transform] { manifest.poses[poseName] ?? [:] }
    private var overlay: [String: CharacterManifest.Transform] = [:]

    func setPose(slot: Int?, animated: Bool) {
        self.slot = slot
        guard perch == nil else { return }
        pending?.cancel()
        guard animated else { return apply(pose, spring: nil) }
        // A short jerk into the `switch` pose, then a spring into the layout pose.
        let hop = 0.1
        if let transition = manifest.poses["switch"] { apply(transition, spring: false, duration: hop) }
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            pending = nil
            apply(pose, spring: true)
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + hop, execute: work)
    }

    private var pending: DispatchWorkItem?

    func setPerch(_ name: String?) {
        perch = name
        pending?.cancel()
        pending = nil
        // At once when leaving a screen edge: an animation would lag behind the pointer and the character would fly above it.
        let isLeavingEdge = name == nil && abs(perchOffset.x) + abs(perchOffset.y) > 4
        apply(pose, spring: isLeavingEdge ? nil : true)
    }

    /// A lasting addition to the pose: sleep. Empty in the normal state.
    func setOverlay(_ value: [String: CharacterManifest.Transform]) {
        overlay = value
        // During a jerk, the pose with the addition is set right after it.
        if pending == nil { apply(pose, spring: true) }
    }

    /// A short movement on top of the pose. Animations add to it and end by themselves.
    func play(_ action: IdleBehavior.Action) {
        for (id, track) in action.tracks {
            guard let layer = id == IdleBehavior.root ? root : parts[id]?.joint else { continue }
            let radians = track.rotation?.map { $0 * .pi / 180 }
            let values = [
                ("transform.rotation.z", radians), ("transform.translation.x", track.x),
                ("transform.translation.y", track.y), ("opacity", track.opacity),
            ]
            for case let (keyPath, values?) in values {
                let animation = CAKeyframeAnimation(keyPath: keyPath)
                animation.values = values
                animation.duration = action.duration
                animation.isAdditive = true
                animation.calculationMode = keyPath == "opacity" ? .linear : .cubic
                layer.add(animation, forKey: "idle." + keyPath)
            }
        }
    }

    /// `spring`: nil is immediate, false is a smooth movement, true is a spring.
    private func apply(_ pose: [String: CharacterManifest.Transform], spring: Bool?, duration: Double = 0) {
        withoutImplicitActions {
            for (id, part) in parts {
                var value = (pose[id] ?? .identity).adding(overlay[id] ?? .identity)
                if perch != nil, part.isBase { value = value.adding(.init(x: perchOffset.x, y: perchOffset.y)) }
                part.joint.opacity = Float(min(max(part.opacity + value.opacity, 0), 1))
                let target = Self.matrix(value)
                // Without idle movements: they are added on their own and would count twice.
                let isPlaying = part.joint.animationKeys()?.contains { $0.hasPrefix("idle.") } ?? false
                let current = isPlaying ? part.joint.transform : part.joint.presentation()?.transform ?? part.joint.transform
                part.joint.transform = target
                part.joint.removeAnimation(forKey: "pose")
                guard let spring, !CATransform3DEqualToTransform(current, target) else { continue }
                let animation: CABasicAnimation
                if spring {
                    animation = makeSpring("transform")
                } else {
                    animation = CABasicAnimation(keyPath: "transform")
                    animation.duration = duration
                    animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
                }
                animation.fromValue = NSValue(caTransform3D: current)
                part.joint.add(animation, forKey: "pose")
            }
        }
    }

    private static func matrix(_ value: CharacterManifest.Transform) -> CATransform3D {
        var matrix = CATransform3DMakeTranslation(value.x, value.y, 0)
        matrix = CATransform3DRotate(matrix, value.rotation * .pi / 180, 0, 0, 1)
        return CATransform3DScale(matrix, value.scale, value.scale, 1)
    }

    // MARK: Swing

    /// The tilt visible now: the spring may not have settled yet.
    var visibleSwing: Double {
        guard manifest.motion.swing != 0, let angle = root.presentation()?.value(forKeyPath: "transform.rotation.z") as? Double
        else { return 0 }
        return angle / (manifest.motion.swing * .pi / 180)
    }

    func setSwing(_ amount: Double) {
        withoutImplicitActions {
            // The mouse moved: from here on it swings the character.
            root.removeAnimation(forKey: "idle.transform.rotation.z")
            for (layer, degrees) in swayLayers {
                layer.removeAnimation(forKey: Self.swayKey)
                layer.setValue(amount * degrees * .pi / 180, forKeyPath: "transform.rotation.z")
            }
        }
    }

    func settle() {
        withoutImplicitActions {
            for (layer, _) in swayLayers {
                let current = layer.value(forKeyPath: "transform.rotation.z") as? Double ?? 0
                guard abs(current) > 0.001 else { continue }
                let spring = makeSpring("transform.rotation.z")
                spring.fromValue = current
                spring.toValue = 0
                layer.setValue(0, forKeyPath: "transform.rotation.z")
                layer.add(spring, forKey: Self.swayKey)
            }
        }
    }

    private var swayLayers: [(CALayer, Double)] {
        [(root, manifest.motion.swing)] + parts.values.filter { $0.swing != 0 }.map { ($0.sway, $0.swing) }
    }

    /// How many animations are still running. Must be zero at rest.
    /// `animationKeys()` does not work for this: Core Animation removes finished ones from the list with a delay.
    var activeAnimations: Int {
        let now = CACurrentMediaTime()
        var count = 0
        for layer in [root] + parts.values.flatMap({ [$0.joint, $0.sway] }) {
            for key in layer.animationKeys() ?? [] {
                guard let animation = layer.animation(forKey: key) else { continue }
                if animation.beginTime == 0 || animation.beginTime + animation.duration > now { count += 1 }
            }
        }
        return count
    }

    private func makeSpring(_ keyPath: String) -> CASpringAnimation {
        let spring = CASpringAnimation(keyPath: keyPath)
        spring.stiffness = manifest.motion.stiffness
        spring.damping = manifest.motion.damping
        spring.duration = min(spring.settlingDuration, 2)
        return spring
    }

    private func withoutImplicitActions(_ body: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        body()
        CATransaction.commit()
    }
}
