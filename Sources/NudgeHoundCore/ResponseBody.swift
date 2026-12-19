import Foundation

public struct ResponseBody: Encodable, Equatable, Sendable {
    public let status: String
    public let problems: [String]?

    public init(status: String, problems: [String]? = nil) {
        self.status = status
        self.problems = problems
    }

    public func encoded() -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return (try? encoder.encode(self)) ?? Data("{}".utf8)
    }
}
