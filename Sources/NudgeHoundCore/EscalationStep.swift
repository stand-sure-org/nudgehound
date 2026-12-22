import Foundation

public struct EscalationStep: Equatable, Sendable {
    public let escalation: Escalation
    public let delay: TimeInterval

    public init(escalation: Escalation, delay: TimeInterval) {
        self.escalation = escalation
        self.delay = delay
    }
}
