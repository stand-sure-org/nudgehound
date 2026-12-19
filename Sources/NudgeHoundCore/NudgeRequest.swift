import Foundation

public struct NudgeRequest: Decodable, Equatable, Sendable {
    public let kind: String?
    public let message: String?
    public let urgency: String?
    public let source: String?
    public let pose: String?

    public init(kind: String?, message: String? = nil, urgency: String? = nil, source: String? = nil, pose: String? = nil) {
        self.kind = kind
        self.message = message
        self.urgency = urgency
        self.source = source
        self.pose = pose
    }
}
