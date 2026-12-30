import Foundation

/// Which layout gets which pose. Keyed by layout ID, not language: two layouts can share a language.
public struct PoseSlots: Equatable, Sendable {
    /// Pose number, starting from zero. Layouts without a number use the rest pose.
    public private(set) var slots: [String: Int]

    public init(slots: [String: Int] = [:]) { self.slots = slots }

    /// Gives free poses to new layouts in order. Poses already given do not change.
    /// `resting`: layouts for which the user chose the rest pose.
    public mutating func update(layouts: [String], poseCount: Int, resting: Set<String> = []) {
        var taken = Set<Int>()
        var result: [String: Int] = [:]
        for id in layouts {
            if let slot = slots[id], (0..<poseCount).contains(slot), taken.insert(slot).inserted { result[id] = slot }
        }
        for id in layouts where result[id] == nil && !resting.contains(id) {
            guard let free = (0..<poseCount).first(where: { !taken.contains($0) }) else { break }
            taken.insert(free)
            result[id] = free
        }
        slots = result
    }

    /// Gives a pose to a layout; if the pose is taken, the two layouts swap. `nil` is the rest pose.
    public mutating func assign(_ slot: Int?, to id: String) {
        let old = slots[id]
        if let slot, let owner = slots.first(where: { $0.value == slot && $0.key != id })?.key { slots[owner] = old }
        slots[id] = slot
    }
}
