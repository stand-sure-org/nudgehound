import Foundation
import NudgeHoundCore

final class RecordingSink: NudgeSink, @unchecked Sendable {
    private let lock = NSLock()
    private var nudges: [Nudge] = []

    var presented: [Nudge] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.nudges
    }

    func present(_ nudge: Nudge) {
        self.lock.lock()
        defer { self.lock.unlock() }
        self.nudges.append(nudge)
    }
}
