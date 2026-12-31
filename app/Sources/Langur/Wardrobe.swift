import AppKit
import LangurCore

/// Flags and clothes for the ball. The pictures are not part of the open source code: without them the app shows no such settings.
@MainActor
final class Wardrobe {
    struct Flag {
        let id: String
        let eye, outline: CGColor
        fileprivate let url: URL

        @MainActor var image: NSImage? { NSImage(contentsOf: url) }
        /// Country name in the language of the interface.
        @MainActor var name: String {
            Locale(identifier: Localization.shared.language).localizedString(forRegionCode: id) ?? id.uppercased()
        }
    }

    /// Frames of a full turn, in layers around the ball.
    struct Outfit: Decodable {
        struct Layers: Decodable { let rim, back, shade, front: String? }
        let frames, columns, rows: Int
        let pxPerPt: Double
        let frame, centre: [Double]
        let layers: Layers
        /// How far the eyes go down, in radians, and how much larger they are.
        let eyePitch, eyeScale: Double
        /// How far the front moves when the ball looks up, in radii for each radian.
        let frontShiftPerPitch: Double
        /// Wide clothes keep the label further from the ball.
        let orbitScale: Double
    }

    static let shared = Wardrobe()

    let flags: [Flag]
    let clothes: [String: Outfit]
    private let folder: URL?
    private let strips = NSCache<NSString, CGImage>()

    private init() {
        let folder = Bundle.main.resourceURL?.appending(path: "Wardrobe")
        self.folder = folder
        func read<Value: Decodable>(_ path: String) -> [String: Value] {
            guard let url = folder?.appending(path: path), let data = try? Data(contentsOf: url) else { return [:] }
            return (try? JSONDecoder().decode([String: Value].self, from: data)) ?? [:]
        }
        let colors: [String: [String: String]] = read("flags/flags.json")
        flags = colors.keys.sorted().compactMap { id in
            guard let url = folder?.appending(path: "flags/\(id).png"), let color = colors[id],
                  let eye = color["eye"].flatMap(CGColor.hex), let outline = color["outline"].flatMap(CGColor.hex) else { return nil }
            return Flag(id: id, eye: eye, outline: outline, url: url)
        }
        clothes = read("clothes/clothes.json")
        strips.totalCostLimit = 24 << 20
    }

    func flag(_ id: String?) -> Flag? { id.flatMap { id in flags.first { $0.id == id } } }

    func image(_ name: String) -> CGImage? {
        folder.flatMap { NSImage(contentsOf: $0.appending(path: "clothes/\(name)")) }?
            .cgImage(forProposedRect: nil, context: nil, hints: nil)
    }

    /// The flag on the ball from all sides, `size` pixels high.
    func strip(of flag: Flag, size: Int) -> CGImage? {
        let key = "\(flag.id) \(size)" as NSString
        if let strip = strips.object(forKey: key) { return strip }
        guard let picture = flag.image?.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let side = picture.width, alpha = CGImageAlphaInfo.premultipliedLast.rawValue
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let isDrawn = pixels.withUnsafeMutableBytes { bytes in
            let context = CGContext(
                data: bytes.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4, space: space, bitmapInfo: alpha
            )
            context?.draw(picture, in: CGRect(x: 0, y: 0, width: side, height: side))
            return context != nil
        }
        let data = Data(BallPaint.strip(picture: pixels, side: side, size: size)), width = size * BallPaint.frames
        guard isDrawn, let provider = CGDataProvider(data: data as CFData), let strip = CGImage(
            width: width, height: size, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: space,
            bitmapInfo: CGBitmapInfo(rawValue: alpha), provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        ) else { return nil }
        strips.setObject(strip, forKey: key, cost: data.count)
        return strip
    }
}

private extension CGColor {
    /// `#rrggbb`
    static func hex(_ text: String) -> CGColor? {
        guard text.count == 7, let value = Int(text.dropFirst(), radix: 16) else { return nil }
        func part(_ shift: Int) -> CGFloat { CGFloat(value >> shift & 255) / 255 }
        return CGColor(srgbRed: part(16), green: part(8), blue: part(0), alpha: 1)
    }
}
