import Foundation

public enum Urgency: String, CaseIterable, Codable, Sendable {
    case low
    case normal
    case high

    public var displaySeconds: Double {
        switch self {
        case .low: 6
        case .normal: 10
        case .high: 20
        }
    }

    public var breaksQuietHours: Bool {
        self == .high
    }
}
