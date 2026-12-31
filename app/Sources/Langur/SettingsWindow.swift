import AppKit
import LangurCore
import SwiftUI

enum SettingsTab: String, CaseIterable {
    case character, languages, general, help, about

    var icon: String {
        switch self {
        case .character: "face.smiling"
        case .languages: "keyboard"
        case .general: "gearshape"
        case .help: "questionmark.circle"
        case .about: "info.circle"
        }
    }
}

/// The settings window. Nothing of it stays in memory after it closes.
@MainActor
final class SettingsWindow: NSObject, NSWindowDelegate {
    @Observable final class Navigation { var tab = SettingsTab.character }

    private let preferences: Preferences
    private let navigation = Navigation()
    private var window: NSWindow?

    init(preferences: Preferences) { self.preferences = preferences }

    var windowNumber: Int? { window?.windowNumber }

    func show(_ tab: SettingsTab? = nil) {
        if let tab { navigation.tab = tab }
        preferences.refreshLayouts()
        if window == nil {
            let window = NSWindow(contentViewController: NSHostingController(
                rootView: SettingsView(preferences: preferences, navigation: navigation)
            ))
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.title = "Langur"
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            self.window = window
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        NSColorPanel.shared.close()
        window?.contentViewController = nil
        window = nil
    }
}

private struct SettingsView: View {
    let preferences: Preferences
    @Bindable var navigation: SettingsWindow.Navigation

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                ForEach(SettingsTab.allCases, id: \.self) { tab in
                    let isCurrent = tab == navigation.tab
                    Button { navigation.tab = tab } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tab.icon).font(.system(size: 20)).frame(height: 24)
                            Text(t("tab.\(tab.rawValue)")).font(.callout).lineLimit(1)
                        }
                        .foregroundStyle(isCurrent ? Color.accentColor : .secondary)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(isCurrent ? Color.secondary.opacity(0.14) : .clear, in: RoundedRectangle(cornerRadius: 8))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .focusEffectDisabled()
                    .accessibilityAddTraits(isCurrent ? .isSelected : [])
                }
            }
            .padding(.vertical, 10)
            Divider()
            Group {
                switch navigation.tab {
                case .character: CharacterPage(preferences: preferences)
                case .languages: LanguagesPage(preferences: preferences)
                case .general: GeneralPage()
                case .help: HelpPage()
                case .about: AboutPage(preferences: preferences)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(width: 600, height: 620)
    }
}

// MARK: Character

private struct CharacterPage: View {
    @Bindable var preferences: Preferences

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                card(t("character.ball"), id: Preferences.ball) {
                    BallPicture(badge: badge, showsLabel: preferences.showsLabel, scale: 3, isLive: preferences.movesWhenIdle, outfit: preferences.outfit)
                        .id("\(preferences.showsLabel) \(preferences.movesWhenIdle) \(preferences.outfit ?? "")")
                }
                card(t("character.plain"), id: Preferences.plainBadge) { BadgePicture(badge: badge, scale: 2) }
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 6)
            Form {
                Section {
                    LabeledContent(t("character.size")) {
                        HStack(spacing: 10) {
                            Image(systemName: "circle.fill").imageScale(.small).font(.caption2)
                            Slider(value: $preferences.size, in: Preferences.sizes, step: 0.25).labelsHidden().frame(width: 200)
                            Image(systemName: "circle.fill").imageScale(.large)
                        }
                        .foregroundStyle(.secondary)
                    }
                    Toggle(isOn: $preferences.movesWhenIdle) {
                        Text(t("character.idle"))
                        Text(t("character.idle.note"))
                    }
                    Toggle(isOn: $preferences.showsLabel) {
                        Text(t("character.label"))
                        Text(t("character.label.note"))
                    }
                }
                .disabled(preferences.character == Preferences.plainBadge)
                if !Wardrobe.shared.clothes.isEmpty {
                    Section(t("character.outfit")) { OutfitRow(preferences: preferences) }
                        .disabled(preferences.character == Preferences.plainBadge)
                }
            }
            .formStyle(.grouped)
        }
    }

    private var badge: Badge {
        preferences.current.map(preferences.badge(of:)) ?? Badge(languages: ["en"], fallbackName: "")
    }

    private func card(_ title: String, id: String, @ViewBuilder picture: () -> some View) -> some View {
        let isChosen = preferences.character == id
        return Button { preferences.character = id } label: {
            VStack(spacing: 8) {
                picture()
                    .frame(width: 174, height: 130)
                    .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                    .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(isChosen ? Color.accentColor : .clear, lineWidth: 3) }
                Text(title).fontWeight(isChosen ? .semibold : .regular)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

private struct OutfitRow: View {
    let preferences: Preferences

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach([nil] + Wardrobe.shared.clothes.keys.sorted().map(Optional.some), id: \.self) { id in
                    let isChosen = preferences.outfit == id
                    Button { preferences.outfit = id } label: {
                        BallPicture(badge: badge, showsLabel: false, scale: 1.2, isLive: false, outfit: id)
                            .frame(width: 52, height: 60)
                            .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                            .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(isChosen ? Color.accentColor : .clear, lineWidth: 2) }
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(id.map { t("outfit.\($0)") } ?? t("character.outfit.none"))
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
                    .help(id.map { t("outfit.\($0)") } ?? t("character.outfit.none"))
                }
            }
        }
    }

    private var badge: Badge {
        preferences.current.map(preferences.badge(of:)) ?? Badge(languages: ["en"], fallbackName: "")
    }
}

private struct BadgePicture: View {
    let badge: Badge
    var scale: CGFloat = 1

    var body: some View {
        Text(badge.label)
            .font(.system(size: 10 * scale, weight: .bold))
            .foregroundStyle(badge.usesDarkText ? .black : .white)
            .frame(width: BadgeView.size.width * scale, height: BadgeView.size.height * scale)
            .background(Color(badge.color), in: RoundedRectangle(cornerRadius: 4 * scale))
    }
}

private extension Color {
    init(_ color: Badge.RGB) { self.init(.sRGB, red: color.red, green: color.green, blue: color.blue) }
}

// MARK: Layouts

private struct LanguagesPage: View {
    let preferences: Preferences

    var body: some View {
        Form {
            Section {
                ForEach(preferences.layouts, id: \.id) { layout in row(layout) }
            } header: {
                Text(t(Wardrobe.shared.flags.isEmpty ? "languages.note" : "languages.note.flag"))
                    .font(.callout).fontWeight(.regular).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .formStyle(.grouped)
    }

    private func row(_ layout: InputSource) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                BadgePicture(badge: preferences.badge(of: layout), scale: 1.25)
                Text(layout.name).font(.headline)
                Spacer()
                if preferences.hasOwnColor(layout) {
                    Button(t("languages.reset")) { preferences.setColor(nil, for: layout) }.buttonStyle(.link)
                }
                if !Wardrobe.shared.flags.isEmpty { FlagButton(preferences: preferences, layout: layout) }
                ColorPicker(t("languages.color"), selection: color(of: layout), supportsOpacity: false)
                    .labelsHidden().help(t("languages.color"))
            }
        }
        .padding(.vertical, 4)
    }

    private func color(of layout: InputSource) -> Binding<Color> {
        Binding {
            Color(preferences.badge(of: layout).color)
        } set: { color in
            guard let color = NSColor(color).usingColorSpace(.sRGB) else { return }
            preferences.setColor(.init(color.redComponent, color.greenComponent, color.blueComponent), for: layout)
        }
    }
}

/// Shows the chosen flag and opens the list of all flags.
private struct FlagButton: View {
    let preferences: Preferences
    let layout: InputSource
    @State private var isOpen = false
    @State private var search = ""

    var body: some View {
        let chosen = Wardrobe.shared.flag(preferences.badge(of: layout).flag)
        Button { isOpen = true } label: {
            HStack(spacing: 6) {
                if let chosen { FlagPicture(flag: chosen, size: 18) }
                Text(chosen?.name ?? t("languages.flag")).lineLimit(1)
            }
        }
        .popover(isPresented: $isOpen, arrowEdge: .bottom) { list(chosen: chosen) }
    }

    private func list(chosen: Wardrobe.Flag?) -> some View {
        VStack(spacing: 10) {
            HStack {
                TextField(t("languages.flag.search"), text: $search).textFieldStyle(.roundedBorder)
                Button(t("languages.flag.none")) { choose(nil) }.disabled(chosen == nil)
            }
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(84)), count: 4), spacing: 10) {
                    ForEach(found, id: \.id) { flag in
                        Button { choose(flag.id) } label: {
                            VStack(spacing: 4) {
                                FlagPicture(flag: flag, size: 40)
                                Text(flag.name).font(.caption).lineLimit(1)
                            }
                            .padding(6).frame(width: 84)
                            .background(flag.id == chosen?.id ? Color.accentColor.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 8))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(flag.name)
                    }
                }
            }
            .frame(height: 260)
        }
        .padding(12).frame(width: 390)
    }

    private var found: [Wardrobe.Flag] {
        let flags = Wardrobe.shared.flags.map { (flag: $0, name: $0.name) }.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        return flags.filter { search.isEmpty || $0.name.localizedStandardContains(search) || $0.flag.id == search.lowercased() }.map(\.flag)
    }

    private func choose(_ id: String?) {
        preferences.setFlag(id, for: layout)
        isOpen = false
    }
}

private struct FlagPicture: View {
    let flag: Wardrobe.Flag
    let size: CGFloat

    var body: some View {
        Image(nsImage: flag.image ?? NSImage()).resizable().frame(width: size, height: size).clipShape(Circle())
            .overlay { Circle().strokeBorder(Color.primary.opacity(0.15)) }
    }
}

// MARK: General, help, about

private struct GeneralPage: View {
    @Bindable private var localization = Localization.shared

    var body: some View {
        Form {
            Picker(t("general.language"), selection: $localization.chosen) {
                Text(t("general.system")).tag("")
                Divider()
                ForEach(Localization.shipped, id: \.code) { Text(verbatim: $0.name).tag($0.code) }
            }
        }
        .formStyle(.grouped)
    }
}

private struct HelpPage: View {
    private static let topics = [
        ("start", "cursorarrow.motionlines"), ("rest", "moon.zzz"), ("colors", "paintpalette"), ("privacy", "hand.raised"),
    ]

    var body: some View {
        Form {
            ForEach(Self.topics, id: \.0) { id, icon in
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: icon).font(.title2).foregroundStyle(Color.accentColor).frame(width: 30)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t("help.\(id).title")).font(.headline)
                        Text(t("help.\(id).text")).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .formStyle(.grouped)
    }
}

enum Links {
    static let source = URL(string: "https://github.com/deeplabua/langur")!
    static let releases = URL(string: "https://github.com/deeplabua/langur/releases")!
    static let support = URL(string: "https://send.monobank.ua/jar/9wBZrcAJ2P")!
}

private struct AboutPage: View {
    let preferences: Preferences

    var body: some View {
        VStack(spacing: 10) {
            BallPicture(badge: Badge(languages: ["en"], fallbackName: ""), showsLabel: true, scale: 4, isLive: true)
                .frame(width: 220, height: 180)
            Text(verbatim: "Langur").font(.largeTitle.bold())
            Text(String(format: t("about.version"), Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"))
                .foregroundStyle(.secondary)
            Text(t("about.tagline"))
            Button(t("menu.updates")) { NSWorkspace.shared.open(Links.releases) }.padding(.top, 8)
            Text(t("about.updates.note")).font(.caption).foregroundStyle(.secondary)
            HStack(spacing: 20) {
                Link(t("about.source"), destination: Links.source)
                Link(t("about.support"), destination: Links.support)
            }
            .padding(.top, 8)
            Text(t("about.license")).font(.caption).foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(20)
    }
}
