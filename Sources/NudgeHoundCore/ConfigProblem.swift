import Foundation

public enum ConfigProblem: Error, Equatable, Sendable {
    case portOutOfRange(Int)
    case tokenTooShort(Int)
    case escalationMinutesNotPositive
}
