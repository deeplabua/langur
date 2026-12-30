import Foundation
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

private func behavior(values: String = "[0,1,0]", part: String = "a") throws -> IdleBehavior {
    try JSONDecoder().decode(IdleBehavior.self, from: Data("""
    {"actions":[{"id":"any","duration":1,"weight":3,"asleep":true,"tracks":{"\(part)":{"rotation":\(values)}}},
                {"id":"onlyEN","duration":1,"weight":1,"poses":["en"],"tracks":{}}],"sleep":{"a":{"rotation":5}}}
    """.utf8))
}

@Test func idlePicksSuitableActionAndAvoidsRepeats() throws {
    let idle = try behavior()
    #expect(idle.pick(pose: "en", previous: nil, random: 0)?.id == "any")
    #expect(idle.pick(pose: "en", previous: nil, random: 0.99)?.id == "onlyEN")
    #expect(idle.pick(pose: "en", previous: "any", random: 0)?.id == "onlyEN")
    #expect(idle.pick(pose: "ru", previous: "any", random: 0.5)?.id == "any")
    #expect(idle.pick(pose: "en", previous: "any", asleep: true, random: 0.99)?.id == "any")
}

@Test func idleRejectsBadTracks() throws {
    let parts: Set = ["a"], poses: Set = ["en", "ru"]
    #expect(try behavior().problem(parts: parts, poses: poses) == nil)
    #expect(try behavior(values: "[0,1]").problem(parts: parts, poses: poses) != nil)
    #expect(try behavior(values: "[0,1,5]").problem(parts: parts, poses: poses) != nil)
    #expect(try behavior(part: "nobody").problem(parts: parts, poses: poses) != nil)
}

@Test func sleepKeepsLanguagePose() {
    let pose = CharacterManifest.Transform(rotation: 20, x: 3)
    #expect(pose.adding(.init(rotation: -5, opacity: 1)) == .init(rotation: 15, x: 3, opacity: 1))
}

@Test func largerPointerMovesGrip() {
    let origin = BadgePlacement.characterOrigin(pointer: CGPoint(x: 500, y: 500), grip: .zero, pointerScale: 2)
    #expect(origin == CGPoint(x: 518, y: 468))
}

@Test func perchComesFirstAndChangesSometimes() {
    var schedule = IdleSchedule(perches: true)
    let first = schedule.next(random: 0.5)
    #expect(first.step == .perch && (2.5...3.5).contains(first.delay))
    let steps = (0..<5).map { _ in schedule.next(random: 0.5).step }
    #expect(steps == [.action, .action, .action, .action, .perch])
}

@Test func builtInPerchPicksAnotherPose() throws {
    let perch = try JSONDecoder().decode(IdleBehavior.Perch.self, from: Data(
        #"{"poses":["sit","lie","hold"],"asleep":"lie","announce":"hold"}"#.utf8
    ))
    for random in [0.0, 0.5, 0.999] { #expect(perch.pick(previous: "sit", random: random) != "sit") }
    #expect(perch.pick(previous: nil, random: 0.999) == "hold")
}
