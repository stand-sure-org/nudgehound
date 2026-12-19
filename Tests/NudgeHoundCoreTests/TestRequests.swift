import Foundation
import NudgeHoundCore

enum TestRequests {
    static let port = 47823
    static let token = "test-token-for-nudgehound-tests"

    static func nudge(
        _ body: String,
        token: String? = TestRequests.token,
        host: String = "127.0.0.1:47823",
        extra: [String: String] = [:]
    ) -> HTTPRequest {
        var headers = ["host": host, "content-type": "application/json"]
        if let token {
            headers["authorization"] = "Bearer \(token)"
        }
        headers.merge(extra) { _, new in new }
        return HTTPRequest(method: "POST", path: "/nudge", headers: headers, body: Data(body.utf8))
    }

    static func get(_ path: String) -> HTTPRequest {
        HTTPRequest(method: "GET", path: path, headers: ["host": "localhost:47823"], body: Data())
    }
}
