import Foundation

public struct Nudge: Equatable, Sendable {
    public let kind: NudgeKind
    public let message: String
    public let urgency: Urgency
    public let source: NudgeSource

    public init(kind: NudgeKind, message: String, urgency: Urgency, source: NudgeSource) {
        self.kind = kind
        self.message = message
        self.urgency = urgency
        self.source = source
    }
}
