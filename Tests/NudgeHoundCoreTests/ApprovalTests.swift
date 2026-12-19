import Foundation
@testable import NudgeHoundCore
import XCTest

final class ApprovalTests: XCTestCase {
    func testRejectedResponseWireFormat() {
        let response = HTTPReplies.rejected([.unknownKind("cat")])

        Approvals.verify(Approvals.render(response.serialized()), named: "rejected-response")
    }

    func testFreshConfigFileFormat() throws {
        let data = try ConfigStore.encode(NudgeHoundConfig.fresh(token: TestRequests.token))

        Approvals.verify(String(decoding: data, as: UTF8.self), named: "fresh-config")
    }
}
