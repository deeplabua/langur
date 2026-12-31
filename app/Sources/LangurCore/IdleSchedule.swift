/// When to move: first after 1.5–3 s of rest, then every 3–6 s; sleep after 5 minutes.
/// Movements go on during sleep, but less often: a frozen character looks broken.
public struct IdleSchedule: Sendable {
    public enum Step: Equatable, Sendable { case action, sleep, dream }

    public static let sleepAfter = 300.0
    /// The character sits still for this many seconds after a key press.
    public static let typingPause = 2.0

    public private(set) var elapsed = 0.0
    private var isFirst = true

    public init() {}

    /// The pause before the next step, and the step. `random` is from 0 to 1.
    public mutating func next(random: Double) -> (delay: Double, step: Step) {
        if elapsed >= Self.sleepAfter { return (6 + 6 * random, .dream) }
        let delay = isFirst ? 1.5 + 1.5 * random : 3 + 3 * random
        isFirst = false
        if elapsed + delay >= Self.sleepAfter {
            defer { elapsed = Self.sleepAfter }
            return (max(0, Self.sleepAfter - elapsed), .sleep)
        }
        elapsed += delay
        return (delay, .action)
    }
}
