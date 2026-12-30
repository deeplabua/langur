import AppKit
import LangurCore

/// A loaded `*.langurchar` folder: the manifest and the part images.
@MainActor
struct CharacterFile {
    struct Image {
        let cgImage: CGImage
        let size: CGSize
    }

    /// With a margin: the character is enlarged up to two times, and the screen multiplies by two more.
    static let scale: CGFloat = 5
    private static let maxFileSize = 1_000_000
    private static let maxPartSide: CGFloat = 128

    let manifest: CharacterManifest
    let images: [String: Image]

    init(folder: URL) throws {
        let folder = folder.resolvingSymlinksInPath()
        manifest = try CharacterManifest.load(from: Self.read("character.json", in: folder))
        var images: [String: Image] = [:]
        for part in manifest.parts { images[part.id] = try Self.render(Self.read(part.image, in: folder), name: part.image) }
        self.images = images
    }

    /// Built-in characters and those the user put into Application Support. Broken ones are skipped.
    static func available() -> [CharacterFile] {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        let folders = [Bundle.main.resourceURL?.appending(path: "Characters"), support?.appending(path: "Langur/Characters")]
        var seen = Set<String>()
        return folders.compactMap { $0 }.flatMap { folder in
            ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [])
                .filter { $0.pathExtension == "langurchar" }
                .sorted { $0.lastPathComponent < $1.lastPathComponent }
        }.compactMap { url in
            do {
                let file = try CharacterFile(folder: url)
                return seen.insert(file.manifest.id).inserted ? file : nil
            } catch {
                NSLog("Langur: %@ was not loaded: %@", url.lastPathComponent, String(describing: error))
                return nil
            }
        }
    }

    private static func read(_ path: String, in folder: URL) throws -> Data {
        let url = folder.appending(path: path).resolvingSymlinksInPath()
        guard url.path.hasPrefix(folder.path + "/") else { throw CharacterManifest.Problem.invalid("\(path): outside the folder") }
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        guard size > 0, size <= maxFileSize else { throw CharacterManifest.Problem.invalid("\(path): file size") }
        return try Data(contentsOf: url)
    }

    private static func render(_ data: Data, name: String) throws -> Image {
        guard let provider = CGDataProvider(data: data as CFData), let page = CGPDFDocument(provider)?.page(at: 1) else {
            throw CharacterManifest.Problem.invalid("\(name): not a PDF")
        }
        let box = page.getBoxRect(.mediaBox)
        guard box.width > 0, box.height > 0, box.width <= maxPartSide, box.height <= maxPartSide,
              let context = CGContext(
                  data: nil, width: Int((box.width * scale).rounded(.up)), height: Int((box.height * scale).rounded(.up)),
                  bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              )
        else { throw CharacterManifest.Problem.invalid("\(name): page size") }
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -box.minX, y: -box.minY)
        context.drawPDFPage(page)
        guard let image = context.makeImage() else { throw CharacterManifest.Problem.invalid("\(name): render") }
        return Image(cgImage: image, size: box.size)
    }
}
