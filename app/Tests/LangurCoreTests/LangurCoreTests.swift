import CoreGraphics
import Testing
@testable import LangurCore

@Test func labelsUsePrimaryLanguage() {
    #expect(Badge(languages: ["en", "af"], fallbackName: "ABC").label == "EN")
    #expect(Badge(languages: ["ru", "bg"], fallbackName: "Russian").label == "RU")
    #expect(Badge(languages: ["uk"], fallbackName: "Ukrainian").label == "UK")
    #expect(Badge(languages: ["zh-Hans"], fallbackName: "Pinyin").label == "ZH")
    #expect(Badge(languages: [], fallbackName: "Unicode Hex").label == "UN")
    #expect(Badge(languages: [], fallbackName: "").label == "?")
}

@Test func mainLayoutsHaveDifferentColors() {
    let colors = ["en", "ru", "uk"].map(Badge.color(for:))
    #expect(colors[0] != colors[1] && colors[1] != colors[2] && colors[0] != colors[2])
}

private let size = CGSize(width: 26, height: 16)
private let main = CGRect(x: 0, y: 0, width: 1728, height: 1117)
private let left = CGRect(x: -1920, y: 200, width: 1920, height: 1080)

@Test func badgeSitsBelowRightOfPointer() {
    #expect(BadgePlacement.origin(pointer: CGPoint(x: 500, y: 500), size: size, screens: [main]) == CGPoint(x: 514, y: 466))
}

@Test(arguments: [
    CGPoint(x: 0, y: 0), CGPoint(x: 1727, y: 0), CGPoint(x: 0, y: 1117), CGPoint(x: 1727, y: 1117),
    CGPoint(x: -1, y: 700), CGPoint(x: -1920, y: 200), CGPoint(x: -1920, y: 1280),
])
func badgeStaysOnPointersScreen(pointer: CGPoint) {
    let badge = CGRect(origin: BadgePlacement.origin(pointer: pointer, size: size, screens: [main, left]), size: size)
    #expect((pointer.x < 0 ? left : main).contains(badge))
    #expect(!badge.contains(pointer))
}

@Test func ownColorKeepsLabelReadable() {
    let badge = Badge(languages: ["en"], fallbackName: "")
    #expect(!badge.usesDarkText)
    let yellow = badge.colored(.init(1, 0.9, 0.2))
    #expect(yellow.label == "EN" && yellow.usesDarkText)
}

@Test func labelStaysVisibleAndClearOfPointerAtEveryEdge() {
    let size = CGSize(width: 26, height: 16), window = CGSize(width: 124, height: 130), grip = CGPoint(x: 6, y: 46)
    let pointers = [0.0, 5, 800, 1690, 1727].flatMap { x in
        [0.0, 5, 40, 62, 63, 78, 79, 600, 1116].map { CGPoint(x: x, y: $0) }
    }
    for pointer in pointers {
        let origin = BadgePlacement.characterOrigin(pointer: pointer, grip: grip)
        // The character always keeps the same place relative to the pointer.
        #expect(origin == CGPoint(x: pointer.x + 3, y: pointer.y - 62))
        let label = BadgePlacement.labelOrigin(
            CGPoint(x: origin.x + 9, y: origin.y - 17), size: size, pointer: pointer, screens: [main]
        )
        let frame = CGRect(origin: label, size: size)
        #expect(main.contains(frame))
        #expect(!frame.intersects(CGRect(x: pointer.x, y: pointer.y - 20, width: 11, height: 20)))
        let place = BadgePlacement.windowOrigin(
            CGPoint(x: origin.x - 40, y: origin.y - 40), size: window, pointer: pointer, screens: [main]
        )
        #expect(main.contains(CGRect(origin: place, size: window)))
        #expect(CGRect(origin: place, size: window).contains(frame))
    }
}
