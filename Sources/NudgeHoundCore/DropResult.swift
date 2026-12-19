import Foundation

public struct DropResult: Equatable, Sendable {
    public let file: String
    public let outcome: NudgeOutcome

    public init(file: String, outcome: NudgeOutcome) {
        self.file = file
        self.outcome = outcome
    }
}
