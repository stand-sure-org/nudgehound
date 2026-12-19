import Foundation

public struct NudgeRequest: Decodable, Equatable, Sendable {
    public let kind: String?
    public let message: String?
    public let urgency: String?

    public init(kind: String?, message: String? = nil, urgency: String? = nil) {
        self.kind = kind
        self.message = message
        self.urgency = urgency
    }
}
