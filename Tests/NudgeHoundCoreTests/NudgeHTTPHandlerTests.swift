import Foundation
@testable import NudgeHoundCore
import XCTest

final class NudgeHTTPHandlerTests: XCTestCase {
    private let sink = RecordingSink()

    private let repeats = RecentNudges(window: 60)

    private func handler(quiet: Bool = false) -> NudgeHTTPHandler {
        NudgeHTTPHandler(
            service: TestServices.make(sink: self.sink, quiet: quiet, repeats: self.repeats),
            gate: TokenGate(token: TestRequests.token),
            port: TestRequests.port
        )
    }

    func testHealthNeedsNoToken() {
        XCTAssertEqual(self.handler().handle(TestRequests.get("/health")), HTTPReplies.healthy)
    }

    func testValidNudgeIsShown() {
        let response = self.handler().handle(TestRequests.nudge(#"{"kind":"eat","message":"Lunch?"}"#))

        XCTAssertEqual(response.status, 202)
        XCTAssertEqual(response.body, ResponseBody(status: "shown").encoded())
        XCTAssertEqual(self.sink.presented.map(\.message), ["Lunch?"])
    }

    func testLinkIsDecodedFromTheBody() {
        let body = #"{"kind":"attention","link":"http://127.0.0.1:47824/#ask=a1&ticket=t"}"#
        _ = self.handler().handle(TestRequests.nudge(body))

        XCTAssertEqual(self.sink.presented.map(\.link?.label), ["127.0.0.1:47824"])
    }

    func testUnsupportedLinkIsRejectedWithoutEchoingIt() {
        let response = self.handler().handle(TestRequests.nudge(#"{"kind":"attention","link":"javascript:secret"}"#))

        XCTAssertEqual(response.status, 422)
        XCTAssertFalse(String(decoding: response.body, as: UTF8.self).contains("secret"))
        XCTAssertTrue(self.sink.presented.isEmpty)
    }

    func testQuietHoursAnswerQuiet() {
        let response = self.handler(quiet: true).handle(TestRequests.nudge(#"{"kind":"eat"}"#))

        XCTAssertEqual(response.body, ResponseBody(status: "quiet").encoded())
        XCTAssertTrue(self.sink.presented.isEmpty)
    }

    func testMissingOrWrongTokenIsUnauthorized() {
        XCTAssertEqual(self.handler().handle(TestRequests.nudge(#"{"kind":"eat"}"#, token: nil)), HTTPReplies.unauthorized)
        XCTAssertEqual(self.handler().handle(TestRequests.nudge(#"{"kind":"eat"}"#, token: "nope")), HTTPReplies.unauthorized)
    }

    func testForeignHostIsForbidden() {
        let request = TestRequests.nudge(#"{"kind":"eat"}"#, host: "evil.example:47823")

        XCTAssertEqual(self.handler().handle(request), HTTPReplies.forbidden)
    }

    func testBrowserOriginIsForbidden() {
        let request = TestRequests.nudge(#"{"kind":"eat"}"#, extra: ["origin": "https://evil.example"])

        XCTAssertEqual(self.handler().handle(request), HTTPReplies.forbidden)
        XCTAssertTrue(self.sink.presented.isEmpty)
    }

    func testNonJSONIsRefused() {
        let request = TestRequests.nudge("kind=eat", extra: ["content-type": "application/x-www-form-urlencoded"])

        XCTAssertEqual(self.handler().handle(request), HTTPReplies.unsupportedMediaType)
    }

    func testBadJSONAndBadKindAreRejected() {
        XCTAssertEqual(self.handler().handle(TestRequests.nudge("{")), HTTPReplies.rejected([.malformedJSON]))
        XCTAssertEqual(self.handler().handle(TestRequests.nudge(#"{"kind":"cat"}"#)), HTTPReplies.rejected([.unknownKind("cat")]))
    }

    func testWrongMethodAndPath() {
        XCTAssertEqual(self.handler().handle(TestRequests.get("/nudge")), HTTPReplies.methodNotAllowed)
        XCTAssertEqual(self.handler().handle(TestRequests.get("/treats")), HTTPReplies.notFound)
    }

    func testSourceAndPoseTravelWithTheNudge() {
        let body = #"{"kind":"attention","source":"cygnus","pose":"card","mood":"ignored"}"#

        let response = self.handler().handle(TestRequests.nudge(body))

        XCTAssertEqual(response.status, 202)
        XCTAssertEqual(self.sink.presented.map(\.caller), ["cygnus"])
        XCTAssertEqual(self.sink.presented.map(\.pose), [.card])
    }

    func testRepeatAnswersDuplicate() {
        _ = self.handler().handle(TestRequests.nudge(#"{"kind":"attention"}"#))

        let response = self.handler().handle(TestRequests.nudge(#"{"kind":"attention"}"#))

        XCTAssertEqual(response.status, 202)
        XCTAssertEqual(response.body, ResponseBody(status: "duplicate").encoded())
        XCTAssertEqual(self.sink.presented.count, 1)
    }

    func testRecallAnswersRecalled() {
        let response = self.handler().handle(TestRequests.nudge(#"{"recall":"req-7f3"}"#))

        XCTAssertEqual(response.status, 202)
        XCTAssertEqual(response.body, ResponseBody(status: "recalled").encoded())
        XCTAssertEqual(self.sink.recalled, ["req-7f3"])
    }
}
