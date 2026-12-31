import Foundation

/// Wraps a flat picture around the ball. The picture repeats on the back, so half a turn is enough.
public enum BallPaint {
    public static let frames = 48
    /// The picture covers a little more than the ball: 101 units for a radius of 100.
    static let margin = 1.01

    /// Number of the frame for a turn in radians.
    public static func frame(turn: Double) -> Int { index(turn, of: frames, in: .pi) }

    /// `count` equal frames cover `period` radians.
    public static func index(_ turn: Double, of count: Int, in period: Double) -> Int {
        let index = Int((turn / period * Double(count)).rounded()) % count
        return index < 0 ? index + count : index
    }

    /// Where to look in the picture, from -1 to 1, for a place on the ball from -1 to 1.
    static func source(_ x: Double, turn: Double) -> Double {
        let angle = asin(min(max(x, -1), 1)) - turn
        return sin(angle - (angle / .pi).rounded() * .pi)
    }

    /// All frames side by side, each `size` × `size` pixels. `picture` is a square with `side` × `side` pixels, 4 bytes each.
    public static func strip(picture: [UInt8], side: Int, size: Int) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: size * size * frames * 4)
        func pixel(_ place: Double) -> Double { min(max((place / margin + 1) / 2 * Double(side) - 0.5, 0), Double(side - 1)) }
        let rows = (0..<size).map { pixel((Double($0) + 0.5) / Double(size) * 2 - 1) }
        for frame in 0..<frames {
            let turn = Double(frame) / Double(frames) * .pi
            for column in 0..<size {
                let x = pixel(source((Double(column) + 0.5) / Double(size) * 2 - 1, turn: turn))
                let left = Int(x), right = min(left + 1, side - 1), partX = x - Double(left)
                for row in 0..<size {
                    let y = rows[row], top = Int(y), bottom = min(top + 1, side - 1), partY = y - Double(top)
                    let target = (row * size * frames + frame * size + column) * 4
                    for channel in 0..<4 {
                        func value(_ x: Int, _ y: Int) -> Double { Double(picture[(y * side + x) * 4 + channel]) }
                        let upper = value(left, top) * (1 - partX) + value(right, top) * partX
                        let lower = value(left, bottom) * (1 - partX) + value(right, bottom) * partX
                        result[target + channel] = UInt8((upper * (1 - partY) + lower * partY).rounded())
                    }
                }
            }
        }
        return result
    }
}
