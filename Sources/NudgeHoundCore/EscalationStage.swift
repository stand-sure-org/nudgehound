import Foundation

public enum EscalationStage: Int, Sendable, Comparable {
    case returns = 1
    case pawPrints
    case sitsOnWindow
    case marks

    public static func < (lhs: EscalationStage, rhs: EscalationStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
