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

    func testADifferentLinkIsStillADuplicate() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink)

        _ = service.submit(NudgeRequest(kind: "attention", link: "https://example.com/a"), source: .http)
        let outcome = service.submit(NudgeRequest(kind: "attention", link: "https://example.com/b"), source: .http)

        guard case .duplicate = outcome else {
            return XCTFail("expected duplicate, got \(outcome)")
        }
        XCTAssertEqual(sink.presented.map(\.link?.url.absoluteString), ["https://example.com/a"])
    }

    func testSameTextWithAnotherIdIsNotADuplicate() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink)

        _ = service.submit(NudgeRequest(kind: "attention", id: "ask-1"), source: .http)
        let outcome = service.submit(NudgeRequest(kind: "attention", id: "ask-2"), source: .http)

        guard case .shown = outcome else {
            return XCTFail("expected shown, got \(outcome)")
        }
        XCTAssertEqual(sink.presented.map(\.id), ["ask-1", "ask-2"])
    }

    func testResendWithTheSameIdIsADuplicate() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink)

        _ = service.submit(NudgeRequest(kind: "attention", source: "supervisor", id: "req-7"), source: .http)
        let outcome = service.submit(NudgeRequest(kind: "attention", source: "escalation", id: "req-7"), source: .http)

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

    func testRecallReachesTheSinkAndAnswersRecalled() {
        let sink = RecordingSink()

        let outcome = TestServices.make(sink: sink).submit(NudgeRequest(kind: nil, recall: " req-7f3 "), source: .http)

        XCTAssertEqual(outcome, .recalled("req-7f3"))
        XCTAssertEqual(sink.recalled, ["req-7f3"])
    }

    func testRecallGoesThroughQuietHours() {
        let sink = RecordingSink()

        _ = TestServices.make(sink: sink, quiet: true).submit(NudgeRequest(kind: nil, recall: "req-7f3"), source: .http)

        XCTAssertEqual(sink.recalled, ["req-7f3"])
    }

    func testBlankOrLongRecallIsRejected() {
        let sink = RecordingSink()
        let service = TestServices.make(sink: sink)
        let long = String(repeating: "i", count: NudgeValidator.maxIdLength + 1)

        XCTAssertEqual(service.submit(NudgeRequest(kind: nil, recall: "  "), source: .http), .rejected([.emptyRecall]))
        XCTAssertEqual(service.submit(NudgeRequest(kind: nil, recall: long), source: .http), .rejected([.idTooLong(65)]))
        XCTAssertTrue(sink.recalled.isEmpty)
    }
}
