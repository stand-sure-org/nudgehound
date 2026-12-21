import Foundation

public struct Nudge: Equatable, Sendable {
    public let kind: NudgeKind
    public let message: String
    public let urgency: Urgency
    public let source: NudgeSource
    public let caller: String?
    public let pose: NudgePose?
    public let id: String?
    public let link: NudgeLink?

    public init(
        kind: NudgeKind,
        message: String,
        urgency: Urgency,
        source: NudgeSource,
        caller: String? = nil,
        pose: NudgePose? = nil,
        id: String? = nil,
        link: NudgeLink? = nil
    ) {
        self.kind = kind
        self.message = message
        self.urgency = urgency
        self.source = source
        self.caller = caller
        self.pose = pose
        self.id = id
        self.link = link
    }
}
