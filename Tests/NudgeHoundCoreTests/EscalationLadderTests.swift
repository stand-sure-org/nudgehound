import NudgeHoundCore
import XCTest

final class EscalationLadderTests: XCTestCase {
    private let ladder = EscalationLadder(delays: [120, 300, 600, 600], lastStage: .marks)

    func testNormalNudgeComesBackAfterTheFirstDelay() {
        let step = self.ladder.next(after: self.nudge(.normal))

        XCTAssertEqual(step, EscalationStep(escalation: Escalation(count: 1, stage: .returns), delay: 120))
    }

    func testEachReturnIsOneStageWorse() {
        let stages = self.run(self.nudge(.normal)).map(\.escalation.stage)

        XCTAssertEqual(stages, [.returns, .pawPrints, .sitsOnWindow, .marks])
    }

    func testReturnsStopWhenTheDelaysRunOut() {
        XCTAssertEqual(self.run(self.nudge(.normal)).map(\.delay), [120, 300, 600, 600])
    }

    func testHighNeverReachesMarking() {
        let stages = self.run(self.nudge(.high)).map(\.escalation.stage)

        XCTAssertEqual(stages, [.returns, .pawPrints, .sitsOnWindow, .sitsOnWindow])
    }

    func testLastStageCapsEveryReturn() {
        let phaseOne = EscalationLadder(delays: [120, 300, 600, 600], lastStage: .returns)
        var nudge = self.nudge(.normal)
        var counts: [Int] = []
        while let step = phaseOne.next(after: nudge) {
            XCTAssertEqual(step.escalation.stage, .returns)
            counts.append(step.escalation.count)
            nudge = nudge.escalated(step.escalation)
        }

        XCTAssertEqual(counts, [1, 2, 3, 4])
    }

    func testLowAndCriticalDoNotEscalateByDefault() {
        XCTAssertNil(self.ladder.next(after: self.nudge(.low)))
        XCTAssertNil(self.ladder.next(after: self.nudge(.critical)))
    }

    func testRequestCanOptOutOrIn() {
        XCTAssertNil(self.ladder.next(after: self.nudge(.normal, escalate: false)))
        XCTAssertNotNil(self.ladder.next(after: self.nudge(.low, escalate: true)))
    }

    func testCriticalNeverComesBackBecauseItNeverLeaves() {
        XCTAssertNil(self.ladder.next(after: self.nudge(.critical, escalate: true)))
    }

    func testCriticalWigglesAfterTheFirstDelay() {
        XCTAssertEqual(self.ladder.wiggleDelay(for: self.nudge(.critical)), 120)
    }

    func testOnlyCriticalWigglesAndItCanOptOut() {
        XCTAssertNil(self.ladder.wiggleDelay(for: self.nudge(.high)))
        XCTAssertNil(self.ladder.wiggleDelay(for: self.nudge(.critical, escalate: false)))
        XCTAssertNil(EscalationLadder(delays: [], lastStage: .marks).wiggleDelay(for: self.nudge(.critical)))
    }

    func testNoDelaysMeansNoEscalation() {
        XCTAssertNil(EscalationLadder(delays: [], lastStage: .marks).next(after: self.nudge(.normal)))
    }

    private func nudge(_ urgency: Urgency, escalate: Bool? = nil) -> Nudge {
        Nudge(kind: .attention, message: "look", urgency: urgency, source: .http, escalate: escalate)
    }

    private func run(_ start: Nudge) -> [EscalationStep] {
        var nudge = start
        var steps: [EscalationStep] = []
        while let step = self.ladder.next(after: nudge) {
            steps.append(step)
            nudge = nudge.escalated(step.escalation)
        }
        return steps
    }
}
