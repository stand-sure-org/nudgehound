import Foundation

public protocol NudgeClock: Sendable {
    func now() -> Date
}
