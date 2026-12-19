import Foundation

public enum NudgeOutcome: Equatable, Sendable {
    case shown(Nudge)
    case quiet(Nudge)
    case duplicate(Nudge)
    case rejected([NudgeProblem])
}
