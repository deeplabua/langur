import AppKit
import LangurCore

/// Movements at rest. Between them there is a single infrequent timer.
@MainActor
final class IdleController {
    /// For testing: divides all pauses. Set with `--idle-speed`.
    static var speed = 1.0
    /// For testing: real typing does not stop the movements.
    static var ignoresTyping = false
    static var log: (String) -> Void = { _ in }

    private let rig: CharacterRig
    private let behavior: IdleBehavior
    private var schedule = IdleSchedule()
    private var timer: Timer?
    private var previous: String?
    private var isAsleep = false
    /// Without the label there is nothing to settle on: the character stays on the pointer.
    private let perch: IdleBehavior.Perch?

    init?(rig: CharacterRig, behavior: IdleBehavior?, showsLabel: Bool) {
        guard let behavior else { return nil }
        perch = showsLabel ? behavior.perch : nil
        self.rig = rig
        self.behavior = behavior
    }

    /// The mouse moved: the character wakes up and grabs the pointer.
    func wake() {
        timer?.invalidate()
        timer = nil
        openEyes()
        if rig.perch != nil {
            rig.setPerch(nil)
            Self.log("idle back")
        }
    }

    private func openEyes() {
        guard isAsleep else { return }
        isAsleep = false
        rig.setOverlay([:])
        Self.log("idle wake")
    }

    /// The mouse stopped: the rest countdown starts again.
    func rest() {
        schedule = IdleSchedule(perches: perch != nil)
        wake()
        plan()
    }

    /// The language changed: a character already on the label lifts it instead of jumping to the pointer.
    func languageChanged() {
        guard let perch, rig.perch != nil else { return rest() }
        openEyes()
        sit(perch.announce)
        schedule = IdleSchedule(perches: true)
        _ = schedule.next(random: 0)
        plan()
    }

    private func sit(_ pose: String) {
        rig.setPerch(pose)
        Self.log("idle perch \(pose)")
    }

    private func plan() {
        let next = schedule.next(random: .random(in: 0..<1))
        wait(next.delay / Self.speed) { controller in controller.perform(next.step) }
    }

    private func perform(_ step: IdleSchedule.Step) {
        // Only the time since the last key press: the system does not say which key it was and asks for no permission.
        let sinceKey = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
        if sinceKey < IdleSchedule.typingPause, !Self.ignoresTyping {
            Self.log("idle quiet")
            return wait(IdleSchedule.typingPause) { $0.perform(step) }
        }
        switch step {
        case .sleep:
            isAsleep = true
            if let perch { sit(perch.asleep) }
            rig.setOverlay(behavior.sleep)
            Self.log("idle sleep")
        case .perch:
            if let perch { sit(perch.pick(previous: rig.perch, random: .random(in: 0..<1))) }
        case .action, .dream:
            if let action = behavior.pick(pose: rig.poseName, previous: previous, asleep: isAsleep, random: .random(in: 0..<1)) {
                previous = action.id
                rig.play(action)
                Self.log("idle \(action.id)\(isAsleep ? " asleep" : "")")
            }
        }
        plan()
    }

    private func wait(_ delay: Double, then body: @escaping @MainActor (IdleController) -> Void) {
        timer?.invalidate()
        let timer = Timer(timeInterval: max(delay, 0.05), repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.timer = nil
                body(self)
            }
        }
        // Precision does not matter: the system can merge this wakeup with others.
        timer.tolerance = delay * 0.2
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }
}
