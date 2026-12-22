import Foundation

public struct Escalations: Sendable {
    public static let quietRecheck: TimeInterval = 60

    private let ladder: EscalationLadder
    private var waiting: [Int: Nudge] = [:]
    private var lastToken = 0

    public init(ladder: EscalationLadder) {
        self.ladder = ladder
    }

    public func wiggleDelay(for nudge: Nudge) -> TimeInterval? {
        self.ladder.wiggleDelay(for: nudge)
    }

    public mutating func left(_ nudge: Nudge, reason: DismissReason) -> ReturnTicket? {
        guard reason == .timedOut, let step = self.ladder.next(after: nudge) else {
            return nil
        }
        return self.hold(nudge.escalated(step.escalation), for: step.delay)
    }

    public mutating func due(_ token: Int, quiet: any QuietPolicy, at date: Date) -> ReturnDue {
        guard let nudge = self.waiting.removeValue(forKey: token) else {
            return .gone
        }
        if quiet.isQuiet(at: date) && !nudge.urgency.breaksQuietHours {
            return .wait(self.hold(nudge, for: Self.quietRecheck))
        }
        return .present(nudge)
    }

    public mutating func presented(_ nudge: Nudge) {
        guard nudge.escalation == nil, let id = nudge.id else {
            return
        }
        self.forget(id: id)
    }

    public mutating func forget(id: String) {
        self.waiting = self.waiting.filter { $0.value.id != id }
    }

    private mutating func hold(_ nudge: Nudge, for delay: TimeInterval) -> ReturnTicket {
        self.lastToken += 1
        self.waiting[self.lastToken] = nudge
        return ReturnTicket(token: self.lastToken, delay: delay)
    }
}
