import Foundation

/// How the ball moves. Distances are in points at normal size, y grows upwards, the zero point is the ball's place at the pointer.
/// `step` is called for every frame until `isSettled`; after that nothing changes and no frames are needed.
public struct BallModel: Sendable {
    public struct Eye: Equatable, Sendable { public let x, y, halfWidth, halfHeight: Double }

    public enum Action: String, CaseIterable, Sendable { case blink, glance, spin, hop }

    public static let radius = 11.0
    /// The ball never falls further behind the pointer than this.
    static let maxLag = 24.0
    static let hopTime = 0.5, orbitTime = 0.5, blinkTime = 0.18, spinTime = 0.9, breathTime = 2.4, mixTime = 0.12
    /// A second language change within this time only changes the color and the label.
    static let calmTime = 1.5
    /// Where the pointer is, seen from the ball.
    static let atPointer = (x: -0.42, y: 0.36)
    static let eyeSpread = 0.4
    static let turn = 2 * Double.pi

    public private(set) var x = 0.0, y = 0.0
    private var speedX = 0.0, speedY = 0.0
    private var roll = 0.0, rollSpeed = 0.0
    private var pitch = 0.0, pitchSpeed = 0.0
    private var gaze = BallModel.atPointer, gazeGoal = BallModel.atPointer
    private var eyelid = 1.0
    /// How far the pointer has moved since the last frame.
    private var travelled = 0.0

    private var now = 0.0
    private var hopStart, orbitStart, blinkStart, spinStart, breathStart, mixStart, lastSwitch: Double?
    private var hopHeight = 0.0

    public var isAsleep = false
    /// How much the way travelled turns the ball. A dressed ball turns slower.
    public var grip = 0.9

    public init() {}

    // MARK: Events

    /// The pointer moved: the ball stays behind for a moment and then rolls after it.
    public mutating func pointerMoved(dx: Double, dy: Double) {
        x -= dx
        y -= dy
        travelled += dx
        let lag = (x * x + y * y).squareRoot()
        if lag > Self.maxLag {
            x *= Self.maxLag / lag
            y *= Self.maxLag / lag
        }
        gazeGoal = (dx == 0 ? gazeGoal.x : dx > 0 ? 0.25 : -0.25, 0)
    }

    /// `elapsed`: seconds since the previous change.
    public mutating func languageChanged(elapsed: Double) {
        mixStart = now
        guard elapsed > Self.calmTime else { return }
        jump(11)
        orbitStart = now
    }

    /// `random` is from 0 to 1.
    public mutating func play(_ action: Action, random: (Double, Double) = (0.5, 0.5)) {
        switch action {
        case .blink: blinkStart = now
        case .glance:
            let isAtPointer = gazeGoal == Self.atPointer
            gazeGoal = isAtPointer ? (random.0 * 1.1 - 0.4, 0.25 - random.1 * 0.6) : Self.atPointer
        case .spin: spinStart = now
        case .hop: jump(6)
        }
    }

    /// One slow breath, so that a sleeping ball does not look frozen.
    public mutating func breathe() { breathStart = now }

    private mutating func jump(_ height: Double) {
        hopStart = now
        hopHeight = height
    }

    // MARK: Time

    public mutating func step(_ time: Double) {
        var left = min(max(time, 0), 0.1)
        while left > 0 {
            advance(min(left, 1.0 / 120))
            left -= 1.0 / 120
        }
    }

    private mutating func advance(_ dt: Double) {
        now += dt
        let before = x
        speedX += (-x * 170 - speedX * 20) * dt
        speedY += (-y * 170 - speedY * 20) * dt
        x += speedX * dt
        y += speedY * dt

        // A real ball: the distance travelled turns it. The limit keeps the eyes from flickering at high speed.
        let distance = travelled + x - before
        travelled = 0
        roll += min(max(distance / Self.radius * grip, -0.35), 0.35)
        if abs(speedX) < 14 {
            let face = (roll / Self.turn).rounded() * Self.turn
            rollSpeed += ((face - roll) * 70 - rollSpeed * 11) * dt
            roll += rollSpeed * dt
        } else {
            rollSpeed = 0
        }
        pitchSpeed += ((min(max(speedY / 400, -0.5), 0.5) - pitch) * 120 - pitchSpeed * 14) * dt
        pitch += pitchSpeed * dt

        if speedX * speedX + speedY * speedY < 400, gazeGoal.y == 0 { gazeGoal = Self.atPointer }
        let follow = min(1, dt * 12)
        gaze.x += (gazeGoal.x - gaze.x) * follow
        gaze.y += (gazeGoal.y - gaze.y) * follow
        eyelid += ((isAsleep ? 0 : 1) - eyelid) * follow

        if hopStart.map({ now - $0 > Self.hopTime + 0.48 }) ?? false { hopStart = nil }
        if orbitStart.map({ now - $0 > Self.orbitTime }) ?? false { orbitStart = nil }
        if blinkStart.map({ now - $0 > Self.blinkTime }) ?? false { blinkStart = nil }
        if spinStart.map({ now - $0 > Self.spinTime }) ?? false { spinStart = nil }
        if breathStart.map({ now - $0 > Self.breathTime }) ?? false { breathStart = nil }
        if mixStart.map({ now - $0 > Self.mixTime }) ?? false { mixStart = nil }
        if isAtRest { settle() }
    }

    private var isAtRest: Bool {
        let face = (roll / Self.turn).rounded() * Self.turn
        return abs(x) + abs(y) < 0.05 && abs(speedX) + abs(speedY) < 0.5
            && abs(roll - face) < 0.005 && abs(rollSpeed) < 0.05 && abs(pitch) + abs(pitchSpeed) < 0.02
            && abs(gaze.x - gazeGoal.x) + abs(gaze.y - gazeGoal.y) < 0.005 && abs(eyelid - (isAsleep ? 0 : 1)) < 0.01
    }

    /// Straight to the resting place, without a movement: also for "Reduce motion".
    public mutating func settle() {
        (x, y, speedX, speedY, travelled) = (0, 0, 0, 0, 0)
        (roll, rollSpeed, pitch, pitchSpeed) = (0, 0, 0, 0)
        if gazeGoal.y == 0 { gazeGoal = Self.atPointer }
        gaze = gazeGoal
        eyelid = isAsleep ? 0 : 1
    }

    /// Stops everything at once.
    public mutating func reset() {
        settle()
        (hopStart, orbitStart, blinkStart, spinStart, breathStart, mixStart) = (nil, nil, nil, nil, nil, nil)
    }

    public var isSettled: Bool {
        hopStart == nil && orbitStart == nil && blinkStart == nil && spinStart == nil && breathStart == nil && mixStart == nil
            && x == 0 && y == 0 && travelled == 0 && roll == 0 && pitch == 0 && gaze == gazeGoal && eyelid == (isAsleep ? 0 : 1)
    }

    // MARK: Picture

    /// 0 is the previous color, 1 is the current one.
    public var colorMix: Double { mixStart.map { min((now - $0) / Self.mixTime, 1) } ?? 1 }

    public var height: Double {
        guard let start = hopStart else { return 0 }
        let part = (now - start) / Self.hopTime
        return part < 1 ? 4 * part * (1 - part) * hopHeight : 0
    }

    /// Positive is wider and lower, negative is narrower and taller.
    public var squash: Double {
        var value = 0.0
        if let start = breathStart { value += sin((now - start) / Self.breathTime * .pi) * 0.05 }
        guard let start = hopStart else { return value }
        let part = (now - start) / Self.hopTime, strength = hopHeight / 11
        if part < 0.2 { return value + 0.12 * sin(part / 0.2 * .pi) * strength }
        if part < 1 { return value - 0.1 * sin(part * .pi) * strength }
        let after = (now - start - Self.hopTime) / 0.48
        return value + 0.2 * exp(-after * 3) * cos(after * 11) * (1 - after) * strength
    }

    /// The eyes are painted on the ball, so they go over the edge when it rolls. `nil` is an eye on the far side.
    public var eyes: [Eye?] { eyes(lowered: 0, enlarged: 1) }

    /// Turn around the vertical axis in radians: 0 is the face to the viewer, positive is to the right.
    public var turned: Double { roll + gaze.x + (spinStart.map { Self.ease((now - $0) / Self.spinTime) * Self.turn } ?? 0) }

    /// How far the ball looks up, in radians.
    public var raised: Double { pitch + gaze.y * 0.8 }

    /// `lowered`: radians down under a hat, which would cover eyes that look up.
    public func eyes(lowered: Double, enlarged: Double) -> [Eye?] {
        let blink = blinkStart.map { abs(cos((now - $0) / Self.blinkTime * .pi)) } ?? 1
        return [-1.0, 1].map { side in
            let across = turned + side * Self.eyeSpread, up = (lowered > 0 ? min(raised, 0) : raised) - lowered
            guard cos(across) * cos(up) > 0.02 else { return nil }
            return Eye(
                x: sin(across) * cos(up) * Self.radius * 0.93, y: sin(up) * Self.radius * 0.93,
                halfWidth: 2.35 * enlarged * max(0.12, cos(across)),
                halfHeight: max(0.45, 3.3 * enlarged * blink * eyelid * cos(up))
            )
        }
    }

    /// The label flies around the ball once after a language change. `nil`: it is in its place.
    /// `depth` below zero is behind the ball.
    public var orbit: (dx: Double, dy: Double, scale: Double, depth: Double)? {
        guard let start = orbitStart else { return nil }
        let place = 0.55, angle = place + Self.ease((now - start) / Self.orbitTime) * Self.turn
        func point(_ angle: Double) -> (x: Double, y: Double) { (cos(angle) * 21, -sin(angle) * 9 - cos(angle) * 3) }
        let depth = sin(angle), home = point(place), now = point(angle)
        return (now.x - home.x, now.y - home.y, depth > 0 ? 1 : 1 + 0.25 * depth, depth)
    }

    private static func ease(_ part: Double) -> Double {
        let part = min(max(part, 0), 1)
        return part < 0.5 ? 4 * part * part * part : 1 - pow(2 - 2 * part, 3) / 2
    }
}
