import NudgeHoundCore
import XCTest

final class TokenTests: XCTestCase {
    private let gate = TokenGate(token: "secret-token-1234")

    func testMatchingBearerIsAllowed() {
        XCTAssertTrue(self.gate.allows(authorization: "Bearer secret-token-1234"))
    }

    func testAnythingElseIsRefused() {
        XCTAssertFalse(self.gate.allows(authorization: nil))
        XCTAssertFalse(self.gate.allows(authorization: "secret-token-1234"))
        XCTAssertFalse(self.gate.allows(authorization: "Bearer secret-token-1235"))
        XCTAssertFalse(self.gate.allows(authorization: "Bearer secret"))
        XCTAssertFalse(self.gate.allows(authorization: "Basic secret-token-1234"))
    }

    func testEmptyTokenNeverAllows() {
        XCTAssertFalse(TokenGate(token: "").allows(authorization: "Bearer "))
    }

    func testGeneratedTokensAreLongHexAndDiffer() {
        let first = TokenGenerator.make()
        let second = TokenGenerator.make()

        XCTAssertEqual(first.count, 64)
        XCTAssertTrue(first.allSatisfy(\.isHexDigit))
        XCTAssertNotEqual(first, second)
    }
}
