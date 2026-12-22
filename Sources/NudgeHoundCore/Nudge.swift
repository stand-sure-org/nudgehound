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
    public let escalate: Bool?
    public let escalation: Escalation?

    public init(
        kind: NudgeKind,
        message: String,
        urgency: Urgency,
        source: NudgeSource,
        caller: String? = nil,
        pose: NudgePose? = nil,
        id: String? = nil,
        link: NudgeLink? = nil,
        escalate: Bool? = nil,
        escalation: Escalation? = nil
    ) {
        self.kind = kind
        self.message = message
        self.urgency = urgency
        self.source = source
        self.caller = caller
        self.pose = pose
        self.id = id
        self.link = link
        self.escalate = escalate
        self.escalation = escalation
    }

    public func escalated(_ escalation: Escalation) -> Nudge {
        Nudge(
            kind: self.kind,
            message: self.message,
            urgency: self.urgency,
            source: self.source,
            caller: self.caller,
            pose: self.pose,
            id: self.id,
            link: self.link,
            escalate: self.escalate,
            escalation: escalation
        )
    }
}
