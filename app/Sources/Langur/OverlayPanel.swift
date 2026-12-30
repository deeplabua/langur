import AppKit
import LangurCore

/// What lives at the pointer: a plain badge or a character.
@MainActor
protocol PointerOverlay: AnyObject {
    func show(_ badge: Badge, slot: Int?)
    func follow(_ pointer: CGPoint)
    func close()
}

/// A transparent panel above everything. Takes no focus and lets clicks through.
@MainActor
class OverlayPanel: NSPanel {
    init(size: CGSize) {
        super.init(
            contentRect: CGRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        setAccessibilityElement(false)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
