import NudgeHoundCore
import XCTest

final class NudgeQueueTests: XCTestCase {
    private func nudge(_ message: String, _ urgency: Urgency = .normal) -> Nudge {
        Nudge(kind: .attention, message: message, urgency: urgency, source: .http)
    }

    func testEmptyQueuePopsNothing() {
        var queue = NudgeQueue(capacity: 3)

        XCTAssertNil(queue.pop())
    }

    func testSameUrgencyComesOutInArrivalOrder() {
        var queue = NudgeQueue(capacity: 3)
        queue.push(self.nudge("a"))
        queue.push(self.nudge("b"))

        XCTAssertEqual([queue.pop(), queue.pop()].map { $0?.message }, ["a", "b"])
    }

    func testMoreUrgentNudgesJumpTheLine() {
        var queue = NudgeQueue(capacity: 3)
        queue.push(self.nudge("later", .low))
        queue.push(self.nudge("now", .critical))
        queue.push(self.nudge("soon", .high))

        XCTAssertEqual([queue.pop(), queue.pop(), queue.pop()].map { $0?.message }, ["now", "soon", "later"])
    }

    func testFullQueueDropsTheLeastUrgentNewestNudge() {
        var queue = NudgeQueue(capacity: 2)
        queue.push(self.nudge("old low", .low))
        queue.push(self.nudge("high", .high))
        queue.push(self.nudge("new low", .low))

        XCTAssertEqual(queue.count, 2)
        XCTAssertEqual([queue.pop(), queue.pop()].map { $0?.message }, ["high", "old low"])
    }

    func testRemovingAnIdDropsOnlyMatchingNudges() {
        var queue = NudgeQueue(capacity: 3)
        queue.push(Nudge(kind: .attention, message: "a", urgency: .high, source: .http, id: "req-1"))
        queue.push(Nudge(kind: .attention, message: "b", urgency: .high, source: .http, id: "req-2"))
        queue.push(Nudge(kind: .attention, message: "c", urgency: .high, source: .http))

        queue.remove(id: "req-1")

        XCTAssertEqual([queue.pop(), queue.pop(), queue.pop()].map { $0?.message }, ["b", "c", nil])
    }
}
