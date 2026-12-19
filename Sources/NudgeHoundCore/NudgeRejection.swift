import Foundation

public struct NudgeRejection: Error, Equatable, Sendable {
    public let problems: [NudgeProblem]

    public init(problems: [NudgeProblem]) {
        self.problems = problems
    }
}
