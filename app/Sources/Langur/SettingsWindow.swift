import AppKit
import LangurCore
import SwiftUI

enum SettingsTab: String, CaseIterable {
    case character, languages, general, help, about

    var icon: String {
        switch self {
        case .character: "pawprint"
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
        .frame(width: 600, height: 580)
    }
}

// MARK: Character

private struct CharacterPage: View {
    @Bindable var preferences: Preferences

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(preferences.characters, id: \.manifest.id) { file in
                        card(file.manifest.name, id: file.manifest.id) {
                            RigPicture(
                                file: file, slot: preferences.current.flatMap(preferences.slot(of:)),
                                badge: preferences.showsLabel ? badge : nil, scale: 2, isLive: preferences.movesWhenIdle
                            )
                            // The live preview is built once, so a change of these settings creates it again.
                            .id("\(preferences.showsLabel) \(preferences.movesWhenIdle)")
                        }
                    }
                    card(t("character.plain"), id: Preferences.plainBadge) { BadgePicture(badge: badge, scale: 2) }
                }
                .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 6)
                .frame(minWidth: 600)
            }
            Form {
                Section {
                    LabeledContent(t("character.size")) {
                        HStack(spacing: 10) {
                            Image(systemName: "pawprint").imageScale(.small)
                            Slider(value: $preferences.size, in: Preferences.sizes, step: 0.25).labelsHidden().frame(width: 200)
                            Image(systemName: "pawprint").imageScale(.large)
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
                    .frame(width: 190, height: 170)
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
                Text(t("languages.note")).font(.callout).fontWeight(.regular).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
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
                ColorPicker(t("languages.color"), selection: color(of: layout), supportsOpacity: false)
                    .labelsHidden().help(t("languages.color"))
            }
            if let file = preferences.file, !file.manifest.layoutPoses.isEmpty {
                HStack(spacing: 8) {
                    ForEach(file.manifest.layoutPoses.indices, id: \.self) { pose(file, slot: $0, layout: layout) }
                    pose(file, slot: nil, layout: layout)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func pose(_ file: CharacterFile, slot: Int?, layout: InputSource) -> some View {
        let isChosen = preferences.slot(of: layout) == slot
        return Button { preferences.choose(slot, for: layout) } label: {
            RigPicture(file: file, slot: slot, scale: 1.2)
                .frame(maxWidth: .infinity).frame(height: 84)
                .background(isChosen ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(isChosen ? Color.accentColor : .clear, lineWidth: 2) }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(slot.map { "\(t("languages.pose")) \($0 + 1)" } ?? t("languages.rest"))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .help(slot == nil ? t("languages.rest") : "")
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
        ("start", "cursorarrow.motionlines"), ("rest", "moon.zzz"), ("poses", "paintpalette"), ("privacy", "hand.raised"),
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
            if let file = preferences.characters.first {
                RigPicture(file: file, slot: 0, badge: Badge(languages: ["en"], fallbackName: ""), scale: 2, isLive: true)
                    .frame(width: 220, height: 180)
            }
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
