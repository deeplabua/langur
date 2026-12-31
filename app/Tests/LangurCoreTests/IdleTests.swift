import Testing
@testable import LangurCore

@Test func idleStartsSoonThenSlowsDownAndSleeps() {
    for random in [0.0, 0.5, 0.999] {
        var schedule = IdleSchedule()
        let first = schedule.next(random: random)
        #expect(first.step == .action && (1.5...3).contains(first.delay))
        var total = first.delay
        var step = first.step
        while step == .action {
            let next = schedule.next(random: random)
            if next.step == .action { #expect((3...6).contains(next.delay)) }
            total += next.delay
            step = next.step
            #expect(total <= IdleSchedule.sleepAfter + 0.001)
        }
        #expect(abs(total - IdleSchedule.sleepAfter) < 0.001)
        // Movements go on during sleep.
        for _ in 0..<3 {
            let dream = schedule.next(random: random)
            #expect(dream.step == .dream && (6...12).contains(dream.delay))
        }
    }
}
