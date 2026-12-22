import Foundation
import NudgeHoundCore
import XCTest

final class NudgeValidatorTests: XCTestCase {
    private let validator = NudgeValidator()

    func testKnownKindGetsDefaultMessageAndNormalUrgency() {
        let result = self.validator.validate(NudgeRequest(kind: "eat"), source: .http)

        XCTAssertEqual(result, .success(Nudge(kind: .eat, message: NudgeKind.eat.defaultMessage, urgency: .normal, source: .http)))
    }

    func testTrimsAndIgnoresCase() {
        let result = self.validator.validate(NudgeRequest(kind: " Break ", message: "  stretch  ", urgency: "HIGH"), source: .menu)

        XCTAssertEqual(result, .success(Nudge(kind: .takeBreak, message: "stretch", urgency: .high, source: .menu)))
    }

    func testMissingKindIsRejected() {
        XCTAssertEqual(self.problems(NudgeRequest(kind: nil)), [.missingKind])
        XCTAssertEqual(self.problems(NudgeRequest(kind: "   ")), [.missingKind])
    }

    func testUnknownKindIsRejected() {
        XCTAssertEqual(self.problems(NudgeRequest(kind: "cat")), [.unknownKind("cat")])
    }

    func testUnknownUrgencyIsRejected() {
        XCTAssertEqual(self.problems(NudgeRequest(kind: "eat", urgency: "asap")), [.unknownUrgency("asap")])
    }

    func testBlankMessageIsRejected() {
        XCTAssertEqual(self.problems(NudgeRequest(kind: "eat", message: " \n ")), [.emptyMessage])
    }

    func testLongMessageIsRejected() {
        let message = String(repeating: "w", count: NudgeValidator.maxMessageLength + 1)

        XCTAssertEqual(self.problems(NudgeRequest(kind: "eat", message: message)), [.messageTooLong(141)])
    }

    func testCollectsEveryProblem() {
        XCTAssertEqual(
            self.problems(NudgeRequest(kind: "cat", message: "", urgency: "asap")),
            [.unknownKind("cat"), .unknownUrgency("asap"), .emptyMessage]
        )
    }

    func testCriticalUrgencyIsAccepted() {
        let result = self.validator.validate(NudgeRequest(kind: "attention", urgency: "Critical"), source: .http)

        XCTAssertEqual(result.nudge?.urgency, .critical)
    }

    func testUnknownUrgencyNamesEveryLevel() {
        XCTAssertEqual(
            NudgeProblem.unknownUrgency("asap").description,
            "unknown urgency 'asap': use one of low, normal, high, critical"
        )
    }

    func testSourceIsTrimmedAndKeptAsCaller() {
        let result = self.validator.validate(NudgeRequest(kind: "eat", source: "  cygnus  "), source: .http)

        XCTAssertEqual(result.nudge?.caller, "cygnus")
        XCTAssertEqual(result.nudge?.source, .http)
    }

    func testBlankOrMissingSourceMeansNoCaller() {
        XCTAssertNil(self.validator.validate(NudgeRequest(kind: "eat", source: "   "), source: .http).nudge?.caller)
        XCTAssertNil(self.validator.validate(NudgeRequest(kind: "eat"), source: .http).nudge?.caller)
    }

    func testLongSourceIsRejected() {
        let source = String(repeating: "s", count: NudgeValidator.maxCallerLength + 1)

        XCTAssertEqual(self.problems(NudgeRequest(kind: "eat", source: source)), [.sourceTooLong(41)])
    }

    func testKnownPoseIsUsedIgnoringCase() {
        let result = self.validator.validate(NudgeRequest(kind: "attention", pose: " Card "), source: .http)

        XCTAssertEqual(result.nudge?.pose, .card)
    }

    func testUnknownOrBlankPoseFallsBackQuietly() {
        XCTAssertNil(self.validator.validate(NudgeRequest(kind: "eat", pose: "squirrel"), source: .http).nudge?.pose)
        XCTAssertNil(self.validator.validate(NudgeRequest(kind: "eat", pose: " "), source: .http).nudge?.pose)
    }

    func testIdIsTrimmedAndKept() {
        XCTAssertEqual(self.validator.validate(NudgeRequest(kind: "eat", id: " req-7f3 "), source: .http).nudge?.id, "req-7f3")
        XCTAssertNil(self.validator.validate(NudgeRequest(kind: "eat", id: "  "), source: .http).nudge?.id)
    }

    func testLongIdIsRejected() {
        let id = String(repeating: "i", count: NudgeValidator.maxIdLength + 1)

        XCTAssertEqual(self.problems(NudgeRequest(kind: "eat", id: id)), [.idTooLong(65)])
    }

    func testLinkIsCarriedOnTheNudge() {
        let nudge = self.validator.validate(NudgeRequest(kind: "eat", link: "https://example.com/x"), source: .http).nudge

        XCTAssertEqual(nudge?.link?.label, "example.com")
    }

    func testBadLinkRejectsTheNudge() {
        XCTAssertEqual(self.problems(NudgeRequest(kind: "eat", link: "javascript:alert(1)")), [.unsupportedLink])
    }

    func testEscalateIsPassedThroughAndFreshNudgesHaveNoEscalation() {
        let nudge = self.validator.validate(NudgeRequest(kind: "eat", escalate: false), source: .http).nudge

        XCTAssertEqual(nudge?.escalate, false)
        XCTAssertNil(nudge?.escalation)
        XCTAssertNil(self.validator.validate(NudgeRequest(kind: "eat"), source: .http).nudge?.escalate)
    }

    func testEscalateDecodesFromJSON() throws {
        let request = try JSONDecoder().decode(NudgeRequest.self, from: Data(#"{"kind":"eat","escalate":true}"#.utf8))

        XCTAssertEqual(request.escalate, true)
    }

    private func problems(_ request: NudgeRequest) -> [NudgeProblem] {
        guard case let .failure(rejection) = self.validator.validate(request, source: .http) else {
            return []
        }
        return rejection.problems
    }
}

private extension Result where Success == Nudge {
    var nudge: Nudge? {
        try? self.get()
    }
}
