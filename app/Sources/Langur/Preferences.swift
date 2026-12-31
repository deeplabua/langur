import Foundation
import LangurCore
import Observation

/// User settings. The window changes them; the app is told through `onOverlay` and `onLayouts`.
@MainActor
@Observable
final class Preferences {
    /// The `character` value for the ball, which is built into the app.
    static let ball = "ball"
    /// The `character` value for the mode without a character.
    static let plainBadge = "badge"
    static let sizes = 0.75...2.0

    private enum Key {
        static let character = "character", hidesLabel = "hidesLabel", staysStill = "staysStill", size = "size"
        static let colors = "layoutColors", flags = "layoutFlags", outfit = "outfit"
    }

    @ObservationIgnored private let store = UserDefaults.standard
    /// The overlay at the pointer has to be created again.
    @ObservationIgnored var onOverlay: () -> Void = {}
    /// Layout colors or flags changed.
    @ObservationIgnored var onLayouts: () -> Void = {}

    var character: String { didSet { store.set(character, forKey: Key.character); onOverlay() } }
    var showsLabel: Bool { didSet { store.set(!showsLabel, forKey: Key.hidesLabel); onOverlay() } }
    var movesWhenIdle: Bool { didSet { store.set(!movesWhenIdle, forKey: Key.staysStill); onOverlay() } }
    var size: Double { didSet { if size != oldValue { store.set(size, forKey: Key.size); onOverlay() } } }
    private(set) var layouts: [InputSource] = []
    private(set) var current: InputSource?
    /// The clothes on the ball; `nil` is none.
    var outfit: String? { didSet { store.set(outfit, forKey: Key.outfit); onOverlay() } }
    private var colors: [String: [Double]]
    private var flags: [String: String]

    init() {
        character = Self.forced ?? store.string(forKey: Key.character) ?? Self.ball
        showsLabel = !store.bool(forKey: Key.hidesLabel)
        movesWhenIdle = !store.bool(forKey: Key.staysStill)
        let saved = store.double(forKey: Key.size)
        size = saved == 0 ? 1 : min(max(saved, Self.sizes.lowerBound), Self.sizes.upperBound)
        colors = store.dictionary(forKey: Key.colors) as? [String: [Double]] ?? [:]
        flags = store.dictionary(forKey: Key.flags) as? [String: String] ?? [:]
        outfit = store.string(forKey: Key.outfit)
        // Earlier versions had other characters.
        if character != Self.plainBadge { character = Self.ball }
        refreshLayouts()
    }

    /// `--character badge` is for testing only; the choice is not saved.
    private static var forced: String? {
        let arguments = CommandLine.arguments
        return arguments.firstIndex(of: "--character").flatMap { arguments.dropFirst($0 + 1).first }
    }

    // MARK: Layouts

    /// Layouts can be added or removed, so the list is read again on every change.
    func refreshLayouts(current source: InputSource? = nil) {
        layouts = InputSource.enabled
        if let source { current = source }
    }

    func badge(of layout: InputSource) -> Badge {
        var badge = layout.badge
        if let color = colors[layout.id], color.count == 3 { badge = badge.colored(.init(color[0], color[1], color[2])) }
        badge.flag = flags[layout.id]
        return badge
    }

    /// `nil` is no flag: the ball has the color of the layout.
    func setFlag(_ flag: String?, for layout: InputSource) {
        flags[layout.id] = flag
        store.set(flags, forKey: Key.flags)
        onLayouts()
    }

    func hasOwnColor(_ layout: InputSource) -> Bool { colors[layout.id] != nil }

    /// `nil` is the default color.
    func setColor(_ color: Badge.RGB?, for layout: InputSource) {
        colors[layout.id] = color.map { [$0.red, $0.green, $0.blue] }
        store.set(colors, forKey: Key.colors)
        onLayouts()
    }
}
