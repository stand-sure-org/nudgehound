import Foundation

public struct Escalation: Equatable, Sendable {
    public let count: Int
    public let stage: EscalationStage

    public init(count: Int, stage: EscalationStage) {
        self.count = count
        self.stage = stage
    }

    public static let needsOutLine = "Really need to go out. Like, now."

    public var line: String {
        switch self.count {
        case 1: "Still here…"
        case 2: "Hello? Still waiting."
        case 3: "I'm not going away."
        default: "Last warning. I know where your windows are."
        }
    }
}
