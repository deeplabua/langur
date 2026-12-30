import Foundation
import LangurCore
import Observation

/// User settings. The window changes them; the app is told through `onOverlay` and `onLayouts`.
@MainActor
@Observable
final class Preferences {
    /// The `character` value for the mode without a character.
    static let plainBadge = "badge"
    static let sizes = 0.75...2.0

    private enum Key {
        static let character = "character", hidesLabel = "hidesLabel", staysStill = "staysStill", size = "size"
        static let slots = "poseSlots", resting = "restingLayouts", colors = "layoutColors"
    }

    @ObservationIgnored private let store = UserDefaults.standard
    @ObservationIgnored let characters = CharacterFile.available()
    /// The overlay at the pointer has to be created again.
    @ObservationIgnored var onOverlay: () -> Void = {}
    /// Layout poses or colors changed.
    @ObservationIgnored var onLayouts: () -> Void = {}

    var character: String { didSet { store.set(character, forKey: Key.character); onOverlay() } }
    var showsLabel: Bool { didSet { store.set(!showsLabel, forKey: Key.hidesLabel); onOverlay() } }
    var movesWhenIdle: Bool { didSet { store.set(!movesWhenIdle, forKey: Key.staysStill); onOverlay() } }
    var size: Double { didSet { if size != oldValue { store.set(size, forKey: Key.size); onOverlay() } } }
    private(set) var layouts: [InputSource] = []
    private(set) var current: InputSource?
    private var slots: PoseSlots
    private var colors: [String: [Double]]

    init() {
        character = store.string(forKey: Key.character) ?? ""
        showsLabel = !store.bool(forKey: Key.hidesLabel)
        movesWhenIdle = !store.bool(forKey: Key.staysStill)
        let saved = store.double(forKey: Key.size)
        size = saved == 0 ? 1 : min(max(saved, Self.sizes.lowerBound), Self.sizes.upperBound)
        slots = PoseSlots(slots: store.dictionary(forKey: Key.slots) as? [String: Int] ?? [:])
        colors = store.dictionary(forKey: Key.colors) as? [String: [Double]] ?? [:]
        // The character may have been deleted.
        if character != Self.plainBadge, !characters.contains(where: { $0.manifest.id == character }) {
            character = characters.first?.manifest.id ?? Self.plainBadge
        }
        refreshLayouts()
    }

    var file: CharacterFile? { characters.first { $0.manifest.id == character } }

    // MARK: Layouts

    /// Layouts can be added or removed, so the list is read again on every change.
    func refreshLayouts(current source: InputSource? = nil) {
        layouts = InputSource.enabled
        if let source { current = source }
        guard let count = file?.manifest.layoutPoses.count, count > 0 else { return }
        var updated = slots
        updated.update(layouts: layouts.map(\.id), poseCount: count, resting: resting)
        if updated != slots { slots = updated; store.set(slots.slots, forKey: Key.slots) }
    }

    func slot(of layout: InputSource) -> Int? { slots.slots[layout.id] }

    private var resting: Set<String> {
        get { Set(store.stringArray(forKey: Key.resting) ?? []) }
        set { store.set(newValue.sorted(), forKey: Key.resting) }
    }

    func choose(_ slot: Int?, for layout: InputSource) {
        let before = Set(slots.slots.keys)
        slots.assign(slot, to: layout.id)
        store.set(slots.slots, forKey: Key.slots)
        // A layout left without a pose by the user must not get one back by itself.
        let after = Set(slots.slots.keys)
        resting = resting.union(before.subtracting(after)).subtracting(after).union(slot == nil ? [layout.id] : [])
        onLayouts()
    }

    func badge(of layout: InputSource) -> Badge {
        guard let color = colors[layout.id], color.count == 3 else { return layout.badge }
        return layout.badge.colored(.init(color[0], color[1], color[2]))
    }

    func hasOwnColor(_ layout: InputSource) -> Bool { colors[layout.id] != nil }

    /// `nil` is the default color.
    func setColor(_ color: Badge.RGB?, for layout: InputSource) {
        colors[layout.id] = color.map { [$0.red, $0.green, $0.blue] }
        store.set(colors, forKey: Key.colors)
        onLayouts()
    }
}
