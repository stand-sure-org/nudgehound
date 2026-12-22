import Foundation

public struct EscalationLadder: Sendable {
    public static let defaultDelays: [TimeInterval] = [120, 300, 600, 600]

    private let delays: [TimeInterval]
    private let lastStage: EscalationStage

    public init(delays: [TimeInterval] = EscalationLadder.defaultDelays, lastStage: EscalationStage) {
        self.delays = delays
        self.lastStage = lastStage
    }

    public func next(after nudge: Nudge) -> EscalationStep? {
        guard self.escalates(nudge) else {
            return nil
        }
        let count = (nudge.escalation?.count ?? 0) + 1
        guard count <= self.delays.count else {
            return nil
        }
        let escalation = Escalation(count: count, stage: self.stage(for: count, urgency: nudge.urgency))
        return EscalationStep(escalation: escalation, delay: self.delays[count - 1])
    }

    public func wiggleDelay(for nudge: Nudge) -> TimeInterval? {
        guard nudge.urgency == .critical, nudge.escalate != false else {
            return nil
        }
        return self.delays.first
    }

    private func escalates(_ nudge: Nudge) -> Bool {
        guard nudge.urgency != .critical else {
            return false
        }
        return nudge.escalate ?? nudge.urgency.escalatesByDefault
    }

    private func stage(for count: Int, urgency: Urgency) -> EscalationStage {
        let wanted = EscalationStage(rawValue: count) ?? .marks
        return min(wanted, self.lastStage, urgency.highestEscalation)
    }
}
