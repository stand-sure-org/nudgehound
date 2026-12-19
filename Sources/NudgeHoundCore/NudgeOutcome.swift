import Foundation

public enum NudgeOutcome: Equatable, Sendable {
    case shown(Nudge)
    case quiet(Nudge)
    case rejected([NudgeProblem])
}
