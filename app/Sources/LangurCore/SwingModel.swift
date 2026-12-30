import Foundation

/// Tilt from mouse speed: the character lags behind the pointer and smoothly catches up.
public struct SwingModel: Sendable {
    /// Share of the full tilt, from -1 to 1. Positive is counterclockwise.
    public private(set) var amount = 0.0
    static let speedForStrongSwing = 1200.0
    static let response = 18.0

    public init(amount: Double = 0) { self.amount = amount }

    public mutating func move(dx: Double, dt: Double) {
        let dt = min(max(dt, 1.0 / 240), 0.05)
        let target = -tanh(dx / dt / Self.speedForStrongSwing)
        amount += (target - amount) * min(1, dt * Self.response)
    }
}
