import AppKit
import LangurCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let preferences = Preferences()
    private lazy var settings = SettingsWindow(preferences: preferences)
    private var overlay: PointerOverlay?
    private var glyph: StatusGlyph?
    private var source: InputSource?
    private var sources: InputSourceMonitor?
    private var pointer: PointerTracker?

    func applicationDidFinishLaunching(_ notification: Notification) {
        IdleClock.log = { [weak self] in self?.log($0) }
        IdleClock.ignoresTyping = CommandLine.arguments.contains("--benchmark")
        if let speed = argument("--idle-speed").flatMap(Double.init) { IdleClock.speed = speed }
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        glyph = StatusGlyph(button: statusItem.button)
        NSApp.mainMenu = Self.windowMenu()
        preferences.onOverlay = { [weak self] in self?.rebuildOverlay() }
        preferences.onLayouts = { [weak self] in self?.refresh() }
        rebuildOverlay()

        let sources = InputSourceMonitor { [weak self] in self?.update($0) }
        self.sources = sources
        sources.refresh()
        // During a benchmark the real mouse would interfere: it would move the same character.
        if !CommandLine.arguments.contains("--benchmark") {
            pointer = PointerTracker { [weak self] in self?.overlay?.follow($0) }
        }

        NotificationCenter.default.addObserver(
            self, selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil
        )
        startDebugModes()
    }

    // MARK: Menu

    /// Built on every opening: the interface language may have changed.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        func add(_ title: String, _ action: Selector, key: String = "") {
            let item = NSMenuItem(title: t(title), action: action, keyEquivalent: key)
            item.target = self
            menu.addItem(item)
        }
        add("menu.settings", #selector(openSettings), key: ",")
        menu.addItem(.separator())
        add("menu.help", #selector(openHelp))
        add("menu.updates", #selector(openReleases))
        add("menu.about", #selector(openAbout))
        menu.addItem(.separator())
        add("menu.quit", #selector(quit), key: "q")
    }

    @objc private func openSettings() { settings.show() }
    @objc private func openHelp() { settings.show(.help) }
    @objc private func openAbout() { settings.show(.about) }
    /// The app itself never goes online: the browser opens the page.
    @objc private func openReleases() { NSWorkspace.shared.open(Links.releases) }
    @objc private func quit() { NSApp.terminate(nil) }

    /// This menu is not visible, but without it ⌘W and ⌘Q do not work in the settings window.
    private static func windowMenu() -> NSMenu {
        let menu = NSMenu(), item = NSMenuItem(), actions = NSMenu()
        actions.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        actions.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.submenu = actions
        menu.addItem(item)
        return menu
    }

    // MARK: Badge or character

    private func rebuildOverlay() {
        overlay?.close()
        let size = preferences.size, showsLabel = preferences.showsLabel, movesWhenIdle = preferences.movesWhenIdle
        if preferences.character == Preferences.ball {
            let window = BallWindow(scale: size, showsLabel: showsLabel, movesWhenIdle: movesWhenIdle, outfit: argument("--outfit") ?? preferences.outfit)
            window.onPlay = { [weak self] in self?.glyph?.play($0, random: $1) }
            overlay = window
        } else {
            overlay = BadgeWindow()
        }
        overlay?.follow(NSEvent.mouseLocation)
        refresh()
    }

    private func refresh() {
        if let source { update(source) }
    }

    private func update(_ source: InputSource) {
        self.source = source
        preferences.refreshLayouts(current: source)
        var badge = preferences.badge(of: source)
        if let flag = argument("--flag") { badge.flag = flag }
        overlay?.show(badge)
        if let title = statusItem.button?.title, !title.isEmpty, title != badge.label { glyph?.languageChanged() }
        statusItem.button?.title = badge.label
        log("layout \(badge.label) \(source.name)")
    }

    @objc private func screensChanged() { overlay?.follow(NSEvent.mouseLocation) }

    // MARK: Debugging

    private func log(_ message: String) {
        guard CommandLine.arguments.contains("--log") else { return }
        FileHandle.standardError.write(Data((message + "\n").utf8))
    }

    private func argument(_ name: String) -> String? {
        let arguments = CommandLine.arguments
        return arguments.firstIndex(of: name).flatMap { arguments.indices.contains($0 + 1) ? arguments[$0 + 1] : nil }
    }

    /// `--language ru` shows a language without touching the system layout; `ru,uk` changes it after 5 s.
    /// `--benchmark` moves only the character, not the mouse: continuously, 120 times per second.
    /// `--benchmark-stop N` stops it after N seconds and reports whether anything still moves.
    /// `--idle-speed 20` shortens the pauses between movements at rest.
    /// `--path "700,10 700,300"` with `--benchmark`: moves the character through the points and stays 5 seconds at each.
    /// `--character badge` shows another character without saving the choice.
    /// `--flag ua` and `--outfit cap` dress the ball without saving the choice.
    /// `--settings languages` opens a settings section.
    private func startDebugModes() {
        if let tab = argument("--settings").flatMap(SettingsTab.init) { settings.show(tab) }
        if let language = argument("--language") {
            let codes = language.split(separator: ",").map(String.init)
            for (index, code) in codes.enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + 5 * Double(index)) { [weak self] in
                    self?.update(InputSource(id: "debug", name: "debug", badge: Badge(languages: [code], fallbackName: code)))
                }
            }
        }
        if let path = argument("--path") { return follow(path) }
        guard CommandLine.arguments.contains("--benchmark") else { return }
        var step = 0.0
        let timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 120, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                step += 0.05
                self?.overlay?.follow(CGPoint(x: 600 + 300 * cos(step), y: 500 + 300 * sin(step)))
            }
        }
        guard let seconds = argument("--benchmark-stop").flatMap(Double.init) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { timer.invalidate() }
        for delay in [0.2, 1, 2.5] {
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds + delay) { [weak self] in
                self?.log("\(delay)s after stop: \(self?.overlay?.isMoving == true ? "still moving" : "at rest")")
            }
        }
    }

    private func follow(_ path: String) {
        let points = path.split(separator: " ").compactMap { pair -> CGPoint? in
            let numbers = pair.split(separator: ",").compactMap { Double($0) }
            return numbers.count == 2 ? CGPoint(x: numbers[0], y: numbers[1]) : nil
        }
        guard var previous = points.first else { return }
        overlay?.follow(previous)
        for (index, point) in points.enumerated().dropFirst() {
            let from = previous
            previous = point
            for step in 1...60 {
                let part = Double(step) / 60
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.5 * Double(index) - 0.5 + part / 2) { [weak self] in
                    self?.overlay?.follow(CGPoint(x: from.x + (point.x - from.x) * part, y: from.y + (point.y - from.y) * part))
                }
            }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
