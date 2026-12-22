import Foundation

public struct NudgeRequest: Decodable, Equatable, Sendable {
    public let kind: String?
    public let message: String?
    public let urgency: String?
    public let source: String?
    public let pose: String?
    public let id: String?
    public let recall: String?
    public let link: String?
    public let escalate: Bool?

    public init(
        kind: String?,
        message: String? = nil,
        urgency: String? = nil,
        source: String? = nil,
        pose: String? = nil,
        id: String? = nil,
        recall: String? = nil,
        link: String? = nil,
        escalate: Bool? = nil
    ) {
        self.kind = kind
        self.message = message
        self.urgency = urgency
        self.source = source
        self.pose = pose
        self.id = id
        self.recall = recall
        self.link = link
        self.escalate = escalate
    }
}
