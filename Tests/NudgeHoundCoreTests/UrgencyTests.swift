import NudgeHoundCore
import XCTest

final class UrgencyTests: XCTestCase {
    func testCriticalStaysUntilDismissed() {
        XCTAssertNil(Urgency.critical.displaySeconds)
        XCTAssertEqual(Urgency.high.displaySeconds, 20)
    }

    func testOnlyHighAndCriticalBreakQuietHours() {
        XCTAssertEqual(Urgency.allCases.filter(\.breaksQuietHours), [.high, .critical])
    }

    func testOnlyCriticalKnocks() {
        XCTAssertEqual(Urgency.allCases.filter(\.knocks), [.critical])
    }

    func testRanksRiseWithUrgency() {
        XCTAssertEqual(Urgency.allCases.sorted(), [.low, .normal, .high, .critical])
    }
}
