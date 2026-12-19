import Foundation
import NudgeHoundCore
import XCTest

final class RecentNudgesTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_000)
    private let recent = RecentNudges(window: 60)

    private func nudge(_ message: String = "Woof", caller: String? = nil, pose: NudgePose? = nil) -> Nudge {
        Nudge(kind: .attention, message: message, urgency: .high, source: .http, caller: caller, pose: pose)
    }

    func testFirstNudgeIsAdmitted() {
        XCTAssertTrue(self.recent.admits(self.nudge(), at: self.start))
    }

    func testSameNudgeInsideTheWindowIsARepeat() {
        _ = self.recent.admits(self.nudge(), at: self.start)

        XCTAssertFalse(self.recent.admits(self.nudge(), at: self.start.addingTimeInterval(59)))
    }

    func testSameNudgeAfterTheWindowIsAdmitted() {
        _ = self.recent.admits(self.nudge(), at: self.start)

        XCTAssertTrue(self.recent.admits(self.nudge(), at: self.start.addingTimeInterval(60)))
    }

    func testDifferentMessageIsAdmitted() {
        _ = self.recent.admits(self.nudge(), at: self.start)

        XCTAssertTrue(self.recent.admits(self.nudge("Something else"), at: self.start))
    }

    func testCallerAndPoseDoNotMakeANudgeDifferent() {
        _ = self.recent.admits(self.nudge(caller: "session-1"), at: self.start)

        XCTAssertFalse(self.recent.admits(self.nudge(caller: "session-2", pose: .card), at: self.start))
    }

    func testRepeatsDoNotExtendTheWindow() {
        _ = self.recent.admits(self.nudge(), at: self.start)
        _ = self.recent.admits(self.nudge(), at: self.start.addingTimeInterval(30))

        XCTAssertTrue(self.recent.admits(self.nudge(), at: self.start.addingTimeInterval(61)))
    }
}
