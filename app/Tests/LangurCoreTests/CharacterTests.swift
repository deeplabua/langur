import Foundation
import Testing
@testable import LangurCore

private func json(
    format: Int = 1, image: String = "parts/a.pdf", parentOfA: String = "null", layoutPoses: String = #"["hang"]"#
) -> Data {
    Data("""
    {"format":\(format),"id":"t","name":"T","size":[40,40],"grip":[6,36],
     "parts":[{"id":"a","image":"\(image)","parent":\(parentOfA),"position":[1,2],"anchor":[0.5,0.5],"z":0},
              {"id":"b","image":"parts/b.pdf","parent":"a","position":[1,2],"anchor":[0.5,0.5],"z":1}],
     "poses":{"hang":{"a":{"rotation":20}},"rest":{}},"layoutPoses":\(layoutPoses),
     "motion":{"stiffness":180,"damping":12,"swing":25}}
    """.utf8)
}

@Test func manifestGivesPoseBySlot() throws {
    let manifest = try CharacterManifest.load(from: json())
    #expect(manifest.pose(slot: 0)["a"] == .init(rotation: 20))
    #expect(manifest.pose(slot: 1).isEmpty)
    #expect(manifest.pose(slot: nil).isEmpty)
}

@Test func manifestRejectsBadFiles() {
    #expect(throws: CharacterManifest.Problem.unsupportedFormat(2)) { try CharacterManifest.load(from: json(format: 2)) }
    for data in [
        json(image: "../secret.pdf"), json(image: "/etc/hosts"), json(parentOfA: #""b""#),
        json(parentOfA: #""nobody""#), json(layoutPoses: #"["missing"]"#), json(layoutPoses: #"["hang","hang"]"#), Data("{}".utf8),
    ] {
        #expect(throws: (any Error).self) { try CharacterManifest.load(from: data) }
    }
}

@Test func bundledMonkeyIsValid() throws {
    let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appending(path: "../../Resources/Characters/monkey.langurchar").standardizedFileURL
    let manifest = try CharacterManifest.load(from: Data(contentsOf: folder.appending(path: "character.json")))
    #expect(manifest.layoutPoses.count == 4)
    for part in manifest.parts { #expect(FileManager.default.fileExists(atPath: folder.appending(path: part.image).path)) }
}

@Test func swingTrailsBehindPointerAndStaysInRange() {
    var swing = SwingModel()
    for _ in 0..<60 { swing.move(dx: 40, dt: 1.0 / 120) }
    #expect(swing.amount < -0.9 && swing.amount >= -1)
    for _ in 0..<120 { swing.move(dx: 0, dt: 1.0 / 120) }
    #expect(abs(swing.amount) < 0.01)
}
