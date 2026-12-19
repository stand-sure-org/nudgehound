import Foundation
import NudgeHoundCore

final class RecordingSink: NudgeSink, @unchecked Sendable {
    private let lock = NSLock()
    private var nudges: [Nudge] = []
    private var recalls: [String] = []

    var presented: [Nudge] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.nudges
    }

    var recalled: [String] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.recalls
    }

    func recall(id: String) {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.recalls.append(id)
    }

    func present(_ nudge: Nudge) {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.nudges.append(nudge)
    }
}
