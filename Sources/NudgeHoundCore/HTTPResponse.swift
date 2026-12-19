import Foundation

public struct HTTPResponse: Equatable, Sendable {
    public let status: Int
    public let reason: String
    public let body: Data

    public init(status: Int, reason: String, body: Data) {
        self.status = status
        self.reason = reason
        self.body = body
    }

    public static func json(_ status: Int, _ reason: String, _ body: ResponseBody) -> HTTPResponse {
        HTTPResponse(status: status, reason: reason, body: body.encoded())
    }

    public func serialized() -> Data {
        let head = [
            "HTTP/1.1 \(self.status) \(self.reason)",
            "Content-Type: application/json",
            "Content-Length: \(self.body.count)",
            "Connection: close",
            "",
            "",
        ].joined(separator: "\r\n")
        return Data(head.utf8) + self.body
    }
}
