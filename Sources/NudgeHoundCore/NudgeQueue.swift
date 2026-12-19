import Foundation

public struct NudgeQueue: Sendable {
    public static let defaultCapacity = 8
    private let capacity: Int
    private var waiting: [Nudge] = []

    public init(capacity: Int = NudgeQueue.defaultCapacity) {
        self.capacity = capacity
    }

    public var count: Int {
        self.waiting.count
    }

    public mutating func push(_ nudge: Nudge) {
        let place = self.waiting.firstIndex { $0.urgency < nudge.urgency } ?? self.waiting.endIndex
        self.waiting.insert(nudge, at: place)
        if self.waiting.count > self.capacity {
            self.waiting.removeLast()
        }
    }

    public mutating func remove(id: String) {
        self.waiting.removeAll { $0.id == id }
    }

    public mutating func pop() -> Nudge? {
        self.waiting.isEmpty ? nil : self.waiting.removeFirst()
    }
}
