import Testing
@testable import LangurCore

private func run(_ ball: inout BallModel, _ seconds: Double, check: (BallModel) -> Void = { _ in }) {
    for _ in 0..<Int(seconds * 120) { ball.step(1.0 / 120); check(ball) }
}

@Test func ballStartsSettledAndLooksAtPointer() {
    let ball = BallModel()
    #expect(ball.isSettled)
    #expect(ball.eyes.count == 2)
    #expect(ball.eyes.allSatisfy { $0 != nil && $0!.y > 0 })
    #expect(ball.eyes[0]!.x + ball.eyes[1]!.x < 0)
}

@Test func ballStaysNearPointerAndComesToRest() {
    var ball = BallModel()
    let home = ball.eyes
    for _ in 0..<240 {
        ball.pointerMoved(dx: 40, dy: -25)
        #expect((ball.x * ball.x + ball.y * ball.y).squareRoot() <= BallModel.maxLag + 0.001)
        ball.step(1.0 / 120)
    }
    #expect(!ball.isSettled)
    run(&ball, 3)
    #expect(ball.isSettled && ball.x == 0 && ball.y == 0 && ball.eyes == home)
}

@Test func rollingHidesEyesBehindEdge() {
    var ball = BallModel()
    var hidden = 0
    for _ in 0..<120 {
        ball.pointerMoved(dx: 4, dy: 0)
        ball.step(1.0 / 120)
        if ball.eyes.contains(where: { $0 == nil }) { hidden += 1 }
        for case let eye? in ball.eyes { #expect((eye.x * eye.x + eye.y * eye.y).squareRoot() <= BallModel.radius) }
    }
    #expect(hidden > 10 && hidden < 110)
}

@Test(arguments: BallModel.Action.allCases) func idleActionsEnd(action: BallModel.Action) {
    var ball = BallModel()
    ball.play(action, random: (0.9, 0.9))
    ball.step(1.0 / 120)
    #expect(!ball.isSettled)
    run(&ball, 2.5)
    #expect(ball.isSettled)
}

@Test func languageChangeJumpsOnceAndStaysCalmWhenRepeated() {
    var ball = BallModel()
    ball.languageChanged(elapsed: 10)
    var top = 0.0, wasBehind = false
    run(&ball, 2) { top = max(top, $0.height); wasBehind = wasBehind || ($0.orbit?.depth ?? 0) < 0 }
    #expect(top > 10 && wasBehind && ball.isSettled && ball.colorMix == 1)

    ball.languageChanged(elapsed: 0.4)
    #expect(ball.colorMix == 0)
    run(&ball, 0.1) { #expect($0.height == 0 && $0.orbit == nil) }
    run(&ball, 0.1)
    #expect(ball.isSettled)
}

@Test func sleepingBallClosesEyesAndRests() {
    var ball = BallModel()
    let open = ball.eyes[1]!.halfHeight
    ball.isAsleep = true
    run(&ball, 2)
    #expect(ball.isSettled && ball.eyes[1]!.halfHeight < open / 5)
    ball.breathe()
    ball.step(0.05)
    #expect(!ball.isSettled)
    run(&ball, 3)
    #expect(ball.isSettled)
}

@Test func ballColorsStayReadable() {
    for code in ["en", "ru", "uk", "de", "fr", "ja", "pl"] {
        let badge = Badge(languages: [code], fallbackName: "")
        #expect(!badge.colored(badge.shades.dark).usesDarkText, "\(code)")
        #expect(!badge.usesDarkEyes)
    }
    #expect(Badge(languages: ["en"], fallbackName: "").colored(.init(1, 1, 1)).usesDarkEyes)
}

@Test func eyesStayBelowHat() {
    let ball = BallModel()
    #expect(ball.raised > 0)
    #expect(ball.eyes(lowered: 0.1, enlarged: 1).allSatisfy { $0!.y < 0 })
}
