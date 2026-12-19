import Foundation

public final class Snooze: @unchecked Sendable {
    private let lock = NSLock()
    private var until: Date?

    public init() {}

    public func snooze(until date: Date) {
        self.locked { self.until = date }
    }

    public func clear() {
        self.locked { self.until = nil }
    }

    public func isActive(at date: Date) -> Bool {
        self.locked { self.until.map { date < $0 } ?? false }
    }

    private func locked<Value>(_ body: () -> Value) -> Value {
        self.lock.lock()
        defer { self.lock.unlock() }
        return body()
    }
}
