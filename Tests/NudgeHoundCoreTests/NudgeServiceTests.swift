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

    func testCriticalBreaksQuietHours() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink, quiet: true)

        _ = service.submit(NudgeRequest(kind: "attention", urgency: "critical"), source: .http)

        XCTAssertEqual(sink.presented.map(\.urgency), [.critical])
    }

    func testRepeatInsideTheWindowIsADuplicate() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink)

        _ = service.submit(NudgeRequest(kind: "attention"), source: .http)
        let outcome = service.submit(NudgeRequest(kind: "attention"), source: .dropFile("again.json"))

        guard case .duplicate = outcome else {
            return XCTFail("expected duplicate, got \(outcome)")
        }
        XCTAssertEqual(sink.presented.count, 1)
    }

    func testQuietNudgeDoesNotCountAsSeen() {
        let sink = RecordingSink()
        let repeats = RecentNudges(window: 60)

        _ = TestServices.make(sink: sink, quiet: true, repeats: repeats).submit(NudgeRequest(kind: "eat"), source: .http)
        let outcome = TestServices.make(sink: sink, repeats: repeats).submit(NudgeRequest(kind: "eat"), source: .http)

        guard case .shown = outcome else {
            return XCTFail("expected shown, got \(outcome)")
        }
    }

    func testMenuTriesAreNeverDuplicates() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink)

        _ = service.submit(NudgeRequest(kind: "eat"), source: .menu)
        _ = service.submit(NudgeRequest(kind: "eat"), source: .menu)

        XCTAssertEqual(sink.presented.count, 2)
    }
}
