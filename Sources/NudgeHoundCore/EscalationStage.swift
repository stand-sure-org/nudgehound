import Foundation

public enum EscalationStage: Int, Sendable, Comparable {
    case returns = 1
    case pawPrints
    case sitsOnWindow
    case marks

    public func displaySeconds(otherwise seconds: Double?) -> Double? {
        self == .marks ? nil : seconds
    }

    public func rendered(polite: Bool) -> EscalationStage {
        polite && self == .marks ? .sitsOnWindow : self
    }

    public static func < (lhs: EscalationStage, rhs: EscalationStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
