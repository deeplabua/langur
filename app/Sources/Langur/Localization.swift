import Foundation
import Observation

/// Interface language: the system one or the one chosen in settings. Changes at once, without a restart.
@MainActor
@Observable
final class Localization {
    static let shared = Localization()

    /// Language names are written in their own language, so they need no translation.
    static let shipped: [(code: String, name: String)] = [
        ("en", "English"), ("uk", "Українська"), ("ru", "Русский"), ("de", "Deutsch"), ("es", "Español"),
        ("fr", "Français"), ("it", "Italiano"), ("ja", "日本語"), ("ko", "한국어"), ("pl", "Polski"),
        ("pt-BR", "Português (Brasil)"), ("tr", "Türkçe"), ("zh-Hans", "简体中文"),
    ]
    private static let key = "interfaceLanguage"

    /// An empty string means the system language.
    var chosen: String {
        didSet {
            UserDefaults.standard.set(chosen, forKey: Self.key)
            bundle = Self.bundle(for: chosen)
        }
    }
    private var bundle: Bundle

    private init() {
        // `--ui-language de` is for testing only; the choice is not saved.
        let arguments = CommandLine.arguments
        let forced = arguments.firstIndex(of: "--ui-language").flatMap { arguments.dropFirst($0 + 1).first }
        let code = forced ?? UserDefaults.standard.string(forKey: Self.key) ?? ""
        chosen = code
        bundle = Self.bundle(for: code)
    }

    /// Code of the language that is shown now.
    var language: String { bundle.bundleURL.deletingPathExtension().lastPathComponent }

    func text(_ key: String) -> String { bundle.localizedString(forKey: key, value: nil, table: nil) }

    private static func bundle(for chosen: String) -> Bundle {
        let codes = shipped.map(\.code)
        let code = codes.contains(chosen)
            ? chosen : Bundle.preferredLocalizations(from: codes, forPreferences: Locale.preferredLanguages).first ?? "en"
        return Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
    }
}

@MainActor func t(_ key: String) -> String { Localization.shared.text(key) }
