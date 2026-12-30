import Foundation

/// What the character does at rest. Actions are added to the language pose and return to it.
public struct IdleBehavior: Decodable, Sendable {
    /// Values at equal time intervals; the first and the last are zero.
    public struct Track: Decodable, Sendable {
        public let rotation, x, y, opacity: [Double]?
        public var all: [[Double]] { [rotation, x, y, opacity].compactMap { $0 } }
    }

    /// Name of the track for the whole character: it swings around the grip point.
    public static let root = "root"

    public struct Action: Decodable, Sendable {
        public let id: String
        public let duration: Double
        public let weight: Double
        /// Poses in which the action fits; any pose if there is no list.
        public let poses: [String]?
        /// Whether the action fits during sleep.
        public let asleep: Bool?
        public let tracks: [String: Track]
    }

    /// Poses on the label: the character lets go of the pointer and settles there. The label then shows the language.
    public struct Perch: Decodable, Sendable {
        public let poses: [String]
        /// The pose for sleep and the pose for a language change.
        public let asleep, announce: String

        /// A random pose other than the current one.
        public func pick(previous: String?, random: Double) -> String {
            let fresh = poses.filter { $0 != previous }
            let pool = fresh.isEmpty ? poses : fresh
            return pool[min(Int(random * Double(pool.count)), pool.count - 1)]
        }
    }

    public let actions: [Action]
    public let perch: Perch?
    /// Added to the language pose during sleep, so the language stays visible.
    public let sleep: [String: CharacterManifest.Transform]

    /// A random action by weight; never the same one twice in a row if there is another.
    public func pick(pose: String, previous: String?, asleep: Bool = false, random: Double) -> Action? {
        let suitable = actions.filter { ($0.poses?.contains(pose) ?? true) && (!asleep || $0.asleep == true) }
        let fresh = suitable.filter { $0.id != previous }
        let pool = fresh.isEmpty ? suitable : fresh
        var rest = random * pool.reduce(0) { $0 + $1.weight }
        for action in pool {
            rest -= action.weight
            if rest < 0 { return action }
        }
        return pool.last
    }

    func problem(parts: Set<String>, poses: Set<String>) -> String? {
        for action in actions {
            guard action.duration > 0, action.duration <= 3 else { return "action \(action.id): duration" }
            guard action.weight > 0 else { return "action \(action.id): weight" }
            guard poses.isSuperset(of: action.poses ?? []) else { return "action \(action.id): unknown pose" }
            for (id, track) in action.tracks {
                guard parts.contains(id) || id == Self.root else { return "action \(action.id): unknown part \(id)" }
                for values in track.all where !(3...32).contains(values.count) || values.first != 0 || values.last != 0 {
                    return "action \(action.id): values of \(id)"
                }
            }
        }
        if let perch {
            guard !perch.poses.isEmpty, poses.isSuperset(of: perch.poses + [perch.asleep, perch.announce]) else { return "perch: unknown pose" }
        }
        for id in sleep.keys where !parts.contains(id) { return "sleep: unknown part \(id)" }
        return nil
    }
}

/// When to move: first after 1.5–3 s of rest, then every 3–6 s; sleep after 5 minutes.
/// Movements go on during sleep, but less often: a frozen character looks broken.
public struct IdleSchedule: Sendable {
    public enum Step: Equatable, Sendable { case action, perch, sleep, dream }

    public static let sleepAfter = 300.0
    /// The character sits still for this many seconds after a key press.
    public static let typingPause = 2.0

    /// The character changes its pose on the label after this many actions.
    static let actionsPerPerch = 4

    public private(set) var elapsed = 0.0
    private let perches: Bool
    private var count = 0

    /// `perches`: the character has a place to settle, so that is its first step.
    public init(perches: Bool = false) { self.perches = perches }

    /// The pause before the next step, and the step. `random` is from 0 to 1.
    public mutating func next(random: Double) -> (delay: Double, step: Step) {
        if elapsed >= Self.sleepAfter { return (6 + 6 * random, .dream) }
        let delay = count > 0 ? 3 + 3 * random : perches ? 2.5 + random : 1.5 + 1.5 * random
        let step: Step = perches && count % (Self.actionsPerPerch + 1) == 0 ? .perch : .action
        count += 1
        if elapsed + delay >= Self.sleepAfter {
            defer { elapsed = Self.sleepAfter }
            return (max(0, Self.sleepAfter - elapsed), .sleep)
        }
        elapsed += delay
        return (delay, step)
    }
}
