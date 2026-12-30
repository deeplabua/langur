import Foundation

/// What the badge shows: a short label and a color.
public struct Badge: Equatable, Sendable {
    public struct RGB: Equatable, Sendable {
        public let red, green, blue: Double
        public init(_ red: Double, _ green: Double, _ blue: Double) {
            self.red = red
            self.green = green
            self.blue = blue
        }
    }

    public let label: String
    /// Lowercase language code such as `en` or `ru`; empty if the system gave none.
    public let language: String
    public private(set) var color: RGB

    /// `languages`: languages of the input source; the first is the main one (`en`, `ru`, `zh-Hans`).
    public init(languages: [String], fallbackName: String) {
        let code = languages.first?.split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init) ?? ""
        let source = code.isEmpty ? fallbackName : code
        label = source.isEmpty ? "?" : String(source.prefix(2)).uppercased()
        language = code.lowercased()
        color = Self.color(for: language)
    }

    /// The same badge in the color chosen by the user.
    public func colored(_ color: RGB) -> Badge {
        var badge = self
        badge.color = color
        return badge
    }

    /// White letters are unreadable on a light color. The threshold is equal contrast with black and white.
    public var usesDarkText: Bool {
        func linear(_ value: Double) -> Double { value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue) > 0.179
    }

    static func color(for code: String) -> RGB {
        switch code {
        case "en": return RGB(0.10, 0.42, 0.90)
        case "ru": return RGB(0.82, 0.16, 0.18)
        case "uk": return RGB(0.58, 0.38, 0.00)
        default:
            // A sum of codes, not hashValue: a language must keep its color between launches.
            let palette = [RGB(0.05, 0.50, 0.32), RGB(0.50, 0.24, 0.76), RGB(0.76, 0.16, 0.50), RGB(0.00, 0.46, 0.54)]
            return palette[code.unicodeScalars.reduce(0) { $0 + Int($1.value) } % palette.count]
        }
    }
}
