import Foundation

public struct SystemClock: NudgeClock {
    public init() {}

    public func now() -> Date {
        Date()
    }
}
