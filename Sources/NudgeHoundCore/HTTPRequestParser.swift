import Foundation

public struct HTTPRequestParser: Sendable {
    public static let maxBytes = 64 * 1024
    private static let headerEnd = Data("\r\n\r\n".utf8)

    public init() {}

    public func parse(_ data: Data) -> HTTPParseResult {
        guard data.count <= Self.maxBytes else {
            return .invalid(HTTPReplies.tooLarge)
        }
        guard let end = data.range(of: Self.headerEnd) else {
            return .incomplete
        }
        guard let head = String(data: data.subdata(in: data.startIndex..<end.lowerBound), encoding: .utf8) else {
            return .invalid(HTTPReplies.badRequest)
        }
        return self.parse(head: head, body: data.subdata(in: end.upperBound..<data.endIndex))
    }

    private func parse(head: String, body: Data) -> HTTPParseResult {
        var lines = head.components(separatedBy: "\r\n")
        let requestLine = lines.removeFirst().split(separator: " ")
        guard requestLine.count == 3 else {
            return .invalid(HTTPReplies.badRequest)
        }
        let headers = self.headers(from: lines)
        guard headers["transfer-encoding"] == nil else {
            return .invalid(HTTPReplies.lengthRequired)
        }
        return self.complete(
            method: String(requestLine[0]),
            path: String(requestLine[1]),
            headers: headers,
            body: body
        )
    }

    private func complete(method: String, path: String, headers: [String: String], body: Data) -> HTTPParseResult {
        guard let length = Int(headers["content-length"] ?? "0"), length >= 0 else {
            return .invalid(HTTPReplies.badRequest)
        }
        guard length <= Self.maxBytes else {
            return .invalid(HTTPReplies.tooLarge)
        }
        guard body.count >= length else {
            return .incomplete
        }
        return .complete(HTTPRequest(method: method, path: path, headers: headers, body: Data(body.prefix(length))))
    }

    private func headers(from lines: [String]) -> [String: String] {
        var headers: [String: String] = [:]
        for line in lines {
            guard let colon = line.firstIndex(of: ":") else {
                continue
            }
            let name = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
            headers[name] = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
        }
        return headers
    }
}
