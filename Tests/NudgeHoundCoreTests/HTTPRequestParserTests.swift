import Foundation
@testable import NudgeHoundCore
import XCTest

final class HTTPRequestParserTests: XCTestCase {
    private let parser = HTTPRequestParser()

    func testParsesACompleteRequest() {
        let raw = "POST /nudge HTTP/1.1\r\nHost: 127.0.0.1:47823\r\nContent-Length: 14\r\n\r\n{\"kind\":\"eat\"}"

        XCTAssertEqual(
            self.parser.parse(Data(raw.utf8)),
            .complete(HTTPRequest(
                method: "POST",
                path: "/nudge",
                headers: ["host": "127.0.0.1:47823", "content-length": "14"],
                body: Data(#"{"kind":"eat"}"#.utf8)
            ))
        )
    }

    func testWaitsForTheRestOfTheHeaders() {
        XCTAssertEqual(self.parser.parse(Data("POST /nudge HTTP/1.1\r\nHost: x".utf8)), .incomplete)
    }

    func testWaitsForTheRestOfTheBody() {
        let raw = "POST /nudge HTTP/1.1\r\nContent-Length: 20\r\n\r\n{\"kind\""

        XCTAssertEqual(self.parser.parse(Data(raw.utf8)), .incomplete)
    }

    func testRefusesChunkedBodies() {
        let raw = "POST /nudge HTTP/1.1\r\nTransfer-Encoding: chunked\r\n\r\n"

        XCTAssertEqual(self.parser.parse(Data(raw.utf8)), .invalid(HTTPReplies.lengthRequired))
    }

    func testRefusesOversizedRequests() {
        let raw = "POST /nudge HTTP/1.1\r\nContent-Length: 999999\r\n\r\n"

        XCTAssertEqual(self.parser.parse(Data(raw.utf8)), .invalid(HTTPReplies.tooLarge))
        XCTAssertEqual(self.parser.parse(Data(count: HTTPRequestParser.maxBytes + 1)), .invalid(HTTPReplies.tooLarge))
    }

    func testRefusesAGarbledRequestLine() {
        XCTAssertEqual(self.parser.parse(Data("HELLO\r\n\r\n".utf8)), .invalid(HTTPReplies.badRequest))
    }
}
