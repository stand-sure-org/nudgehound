import Foundation
import NudgeHoundCore
import XCTest

final class EscalationsTests: XCTestCase {
    private var escalations = Escalations(ladder: EscalationLadder(delays: [120, 300], lastStage: .marks))
    private let now = Date(timeIntervalSince1970: 1_000_000)
    private let awake = FixedQuiet(quiet: false)

    func testTimedOutNudgeIsTicketedAndComesBackEscalated() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(), reason: .timedOut))

        XCTAssertEqual(ticket.delay, 120)
        let due = self.escalations.due(ticket.token, quiet: self.awake, at: self.now)
        XCTAssertEqual(due, .present(self.nudge().escalated(Escalation(count: 1, stage: .returns))))
    }

    func testOnlyATimeoutStartsTheLadder() {
        for reason in [DismissReason.clicked, .recalled, .menu] {
            XCTAssertNil(self.escalations.left(self.nudge(), reason: reason), "\(reason)")
        }
    }

    func testATicketIsUsedOnce() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(), reason: .timedOut))
        _ = self.escalations.due(ticket.token, quiet: self.awake, at: self.now)

        XCTAssertEqual(self.escalations.due(ticket.token, quiet: self.awake, at: self.now), .gone)
    }

    func testRecallForgetsAWaitingReturn() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(id: "build-1"), reason: .timedOut))
        self.escalations.forget(id: "build-1")

        XCTAssertEqual(self.escalations.due(ticket.token, quiet: self.awake, at: self.now), .gone)
    }

    func testAFreshNudgeWithTheSameIdReplacesTheWaitingReturn() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(id: "build-1"), reason: .timedOut))
        self.escalations.presented(self.nudge(id: "build-1"))

        XCTAssertEqual(self.escalations.due(ticket.token, quiet: self.awake, at: self.now), .gone)
    }

    func testAReturningNudgeDoesNotCancelItself() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(id: "build-1"), reason: .timedOut))
        self.escalations.presented(self.nudge(id: "build-1").escalated(Escalation(count: 1, stage: .returns)))

        XCTAssertNotEqual(self.escalations.due(ticket.token, quiet: self.awake, at: self.now), .gone)
    }

    func testQuietHoursHoldTheReturnAndCheckAgainLater() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(), reason: .timedOut))
        let held = self.escalations.due(ticket.token, quiet: FixedQuiet(quiet: true), at: self.now)

        guard case let .wait(again) = held else {
            return XCTFail("expected a wait, got \(held)")
        }
        XCTAssertEqual(again.delay, Escalations.quietRecheck)
        XCTAssertEqual(self.escalations.due(again.token, quiet: self.awake, at: self.now), .present(self.nudge().escalated(Escalation(count: 1, stage: .returns))))
    }

    func testHighBreaksQuietHoursOnItsWayBack() throws {
        let ticket = try XCTUnwrap(self.escalations.left(self.nudge(urgency: .high), reason: .timedOut))

        guard case .present = self.escalations.due(ticket.token, quiet: FixedQuiet(quiet: true), at: self.now) else {
            return XCTFail("high should come back during quiet hours")
        }
    }

    func testTheLadderEndsAfterTheLastDelay() {
        let last = self.nudge().escalated(Escalation(count: 2, stage: .pawPrints))

        XCTAssertNil(self.escalations.left(last, reason: .timedOut))
    }

    func testWiggleDelayComesFromTheLadder() {
        XCTAssertEqual(self.escalations.wiggleDelay(for: self.nudge(urgency: .critical)), 120)
        XCTAssertNil(self.escalations.wiggleDelay(for: self.nudge(urgency: .normal)))
    }

    private func nudge(id: String? = nil, urgency: Urgency = .normal) -> Nudge {
        Nudge(kind: .attention, message: "look", urgency: urgency, source: .http, id: id)
    }
}
