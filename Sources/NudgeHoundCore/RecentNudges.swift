import Foundation

public final class RecentNudges: RepeatPolicy, @unchecked Sendable {
    public static let defaultWindow: TimeInterval = 60
    private let window: TimeInterval
    private let lock = NSLock()
    private var firstSeen: [RepeatKey: Date] = [:]

    public init(window: TimeInterval = RecentNudges.defaultWindow) {
        self.window = window
    }

    public func admits(_ nudge: Nudge, at date: Date) -> Bool {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.forgetOlder(than: date.addingTimeInterval(-self.window))
        let key = RepeatKey(nudge)
        guard self.firstSeen[key] == nil else {
            return false
        }
        self.firstSeen[key] = date
        return true
    }

    private func forgetOlder(than cutoff: Date) {
        self.firstSeen = self.firstSeen.filter { $0.value > cutoff }
    }
}
