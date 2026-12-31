import Foundation
import Testing
@testable import LangurCore

@Test func frameNumbersWrapAround() {
    #expect(BallPaint.frame(turn: 0) == 0)
    #expect(BallPaint.frame(turn: .pi) == 0)
    #expect(BallPaint.frame(turn: -.pi / 48) == 47)
    #expect(BallPaint.index(-0.42, of: 48, in: 2 * .pi) == 45)
}

@Test func paintTurnsWithTheBall() {
    #expect(abs(BallPaint.source(0, turn: 0)) < 0.001)
    #expect(abs(BallPaint.source(sin(0.3), turn: 0.3)) < 0.001)
    // The back shows the same picture.
    #expect(abs(BallPaint.source(0.2, turn: .pi) - 0.2) < 0.001)
}

@Test func stripKeepsRowsAndMovesColumns() {
    // Upper left quarter is red, the rest is transparent.
    let side = 8
    var picture = [UInt8](repeating: 0, count: side * side * 4)
    for y in 0..<4 { for x in 0..<4 { picture[(y * side + x) * 4] = 255 } }
    let size = 20, strip = BallPaint.strip(picture: picture, side: side, size: size)
    func red(_ frame: Int, _ x: Int, _ y: Int) -> UInt8 { strip[(y * size * BallPaint.frames + frame * size + x) * 4] }
    #expect(red(0, 4, 4) == 255 && red(0, 15, 4) == 0 && red(0, 4, 15) == 0)
    // Turned to the right by 45°, the edge of the red part has moved past the middle.
    #expect(red(12, 10, 4) == 255 && red(12, 10, 15) == 0)
}
