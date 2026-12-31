import AppKit
import LangurCore

/// Decides when a character moves at rest. Between the movements there is a single infrequent timer.
@MainActor
final class IdleClock {
    /// For testing: divides all pauses. Set with `--idle-speed`.
    static var speed = 1.0
    /// For testing: real typing does not stop the movements.
    static var ignoresTyping = false
    static var log: (String) -> Void = { _ in }

    var onStep: (IdleSchedule.Step) -> Void = { _ in }
    private var schedule = IdleSchedule()
    private var timer: Timer?

    /// `skipsFirst`: the first step has just been made.
    func start(skipsFirst: Bool = false) {
        schedule = IdleSchedule()
        if skipsFirst { _ = schedule.next(random: 0) }
        plan()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func plan() {
        let next = schedule.next(random: .random(in: 0..<1))
        wait(next.delay / Self.speed, for: next.step)
    }

    private func perform(_ step: IdleSchedule.Step) {
        // Only the time since the last key press: the system does not say which key it was and asks for no permission.
        let sinceKey = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
        if sinceKey < IdleSchedule.typingPause, !Self.ignoresTyping {
            Self.log("idle quiet")
            return wait(IdleSchedule.typingPause, for: step)
        }
        onStep(step)
        plan()
    }

    private func wait(_ delay: Double, for step: IdleSchedule.Step) {
        stop()
        let timer = Timer(timeInterval: max(delay, 0.05), repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.timer = nil
                self?.perform(step)
            }
        }
        // Precision does not matter: the system can merge this wakeup with others.
        timer.tolerance = delay * 0.2
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }
}
