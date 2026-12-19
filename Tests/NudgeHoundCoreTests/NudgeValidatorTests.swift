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

    private func problems(_ request: NudgeRequest) -> [NudgeProblem] {
        guard case let .failure(rejection) = self.validator.validate(request, source: .http) else {
            return []
        }
        return rejection.problems
    }
}
