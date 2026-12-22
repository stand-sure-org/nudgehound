import Foundation

public enum Urgency: String, CaseIterable, Codable, Sendable, Comparable {
    case low
    case normal
    case high
    case critical

    public var displaySeconds: Double? {
        switch self {
        case .low: 6
        case .normal: 10
        case .high: 20
        case .critical: nil
        }
    }

    public var breaksQuietHours: Bool {
        self >= .high
    }

    public var escalatesByDefault: Bool {
        self == .normal || self == .high
    }

    public var highestEscalation: EscalationStage {
        self >= .high ? .sitsOnWindow : .marks
    }

    public var knocks: Bool {
        self == .critical
    }

    public static func < (lhs: Urgency, rhs: Urgency) -> Bool {
        lhs.rank < rhs.rank
    }

    private var rank: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}
