import NudgeHoundCore
import XCTest

final class NudgeServiceTests: XCTestCase {
    func testValidNudgeIsShown() {
        let sink = RecordingSink()
        let outcome = TestServices.make(sink: sink).submit(NudgeRequest(kind: "attention"), source: .http)

        guard case let .shown(nudge) = outcome else {
            return XCTFail("expected shown, got \(outcome)")
        }
        XCTAssertEqual(sink.presented, [nudge])
    }

    func testQuietHoursHoldNormalNudges() {
        let sink = RecordingSink()
        let outcome = TestServices.make(sink: sink, quiet: true).submit(NudgeRequest(kind: "eat"), source: .http)

        guard case .quiet = outcome else {
            return XCTFail("expected quiet, got \(outcome)")
        }
        XCTAssertTrue(sink.presented.isEmpty)
    }

    func testHighUrgencyBreaksQuietHours() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink, quiet: true)

        _ = service.submit(NudgeRequest(kind: "suspicious", urgency: "high"), source: .http)

        XCTAssertEqual(sink.presented.map(\.kind), [.suspicious])
    }

    func testRejectedNudgeIsNotShown() {
        let sink = RecordingSink()
        let outcome = TestServices.make(sink: sink).submit(NudgeRequest(kind: "cat"), source: .http)

        XCTAssertEqual(outcome, .rejected([.unknownKind("cat")]))
        XCTAssertTrue(sink.presented.isEmpty)
    }
}
