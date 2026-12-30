import AppKit

/// Follows the pointer through mouse events. No timer at rest, no permissions needed.
@MainActor
final class PointerTracker {
    private var monitors: [Any] = []
    private var updatePending = false
    private let onMove: (CGPoint) -> Void

    init(onMove: @escaping (CGPoint) -> Void) {
        self.onMove = onMove
        let events: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
        if let global = NSEvent.addGlobalMonitorForEvents(matching: events, handler: { [weak self] _ in
            MainActor.assumeIsolated { self?.schedule() }
        }) { monitors.append(global) }
        // The global monitor does not see the app's own events, for example over its menu.
        if let local = NSEvent.addLocalMonitorForEvents(matching: events, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.schedule() }
            return event
        }) { monitors.append(local) }
    }

    /// A mouse can send up to 1000 events per second; the window moves at most about 120 times.
    private func schedule() {
        guard !updatePending else { return }
        updatePending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(8)) { [weak self] in
            guard let self else { return }
            updatePending = false
            onMove(NSEvent.mouseLocation)
        }
    }
}
