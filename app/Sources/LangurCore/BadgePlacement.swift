import CoreGraphics

/// Badge position: below and to the right of the pointer, or on the other side at a screen edge.
/// AppKit coordinates: the origin is at the bottom left, y grows upwards.
public enum BadgePlacement {
    static let gapX: CGFloat = 14
    static let gapBelow: CGFloat = 18
    static let gapAbove: CGFloat = 6

    public static func origin(pointer: CGPoint, size: CGSize, screens: [CGRect]) -> CGPoint {
        var origin = CGPoint(x: pointer.x + gapX, y: pointer.y - gapBelow - size.height)
        guard let screen = screen(for: pointer, in: screens) else { return origin }

        if origin.x + size.width > screen.maxX { origin.x = pointer.x - gapX - size.width }
        if origin.y < screen.minY { origin.y = pointer.y + gapAbove }
        origin.x = min(max(origin.x, screen.minX), screen.maxX - size.width)
        origin.y = min(max(origin.y, screen.minY), screen.maxY - size.height)
        return origin
    }

    /// Character canvas: the grip point is on the tail of the arrow, the tip stays free.
    /// The place relative to the pointer never changes: at an edge the character goes off screen and the label stays visible.
    public static func characterOrigin(pointer: CGPoint, grip: CGPoint, pointerScale: CGFloat = 1) -> CGPoint {
        CGPoint(x: pointer.x + 9 * pointerScale - grip.x, y: pointer.y - 16 * pointerScale - grip.y)
    }

    /// Character label: at its own `origin`, or pressed against the screen edge and clear of the arrow.
    public static func labelOrigin(
        _ origin: CGPoint, size: CGSize, pointer: CGPoint, pointerScale: CGFloat = 1, screens: [CGRect]
    ) -> CGPoint {
        guard let screen = screen(for: pointer, in: screens) else { return origin }
        var place = CGPoint(
            x: min(max(origin.x, screen.minX), screen.maxX - size.width - 1), y: max(origin.y, screen.minY + 1)
        )
        // The label has moved up to the arrow: it stands to the right of it, or to the left in the right corner.
        if place.y + size.height > pointer.y - 22 * pointerScale {
            place.x = max(place.x, pointer.x + 12 * pointerScale)
            if place.x + size.width > screen.maxX { place.x = pointer.x - 4 - size.width }
        }
        return place
    }

    /// The whole window stays on the pointer's screen. Otherwise macOS can show a stuck frame past the edge.
    public static func windowOrigin(_ origin: CGPoint, size: CGSize, pointer: CGPoint, screens: [CGRect]) -> CGPoint {
        guard let screen = screen(for: pointer, in: screens) else { return origin }
        return CGPoint(
            x: min(max(origin.x, screen.minX), max(screen.minX, screen.maxX - size.width)),
            y: min(max(origin.y, screen.minY), max(screen.minY, screen.maxY - size.height))
        )
    }

    /// At the top edge the pointer gives y == maxY, which `CGRect.contains` does not include.
    static func screen(for point: CGPoint, in screens: [CGRect]) -> CGRect? {
        screens.first { $0.contains(point) }
            ?? screens.first {
                point.x >= $0.minX && point.x <= $0.maxX && point.y >= $0.minY && point.y <= $0.maxY
            }
    }
}
