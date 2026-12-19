import Foundation
import NudgeHoundCore
import XCTest

final class QuietScheduleTests: XCTestCase {
    func testSnoozeIsQuietUntilItEnds() {
        let snooze = Snooze()
        let schedule = QuietSchedule(hours: nil, snooze: snooze)
        let start = Date(timeIntervalSince1970: 1_000)

        snooze.snooze(until: start.addingTimeInterval(60))

        XCTAssertTrue(schedule.isQuiet(at: start))
        XCTAssertFalse(schedule.isQuiet(at: start.addingTimeInterval(60)))
    }

    func testClearingSnoozeEndsIt() {
        let snooze = Snooze()
        let schedule = QuietSchedule(hours: nil, snooze: snooze)
        let start = Date(timeIntervalSince1970: 1_000)
        snooze.snooze(until: start.addingTimeInterval(60))

        snooze.clear()

        XCTAssertFalse(schedule.isQuiet(at: start))
    }

    func testQuietHoursApplyWithoutSnooze() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let hours = QuietHours(start: TimeOfDay(hour: 22, minute: 0), end: TimeOfDay(hour: 7, minute: 0))
        let schedule = QuietSchedule(hours: hours, snooze: Snooze(), calendar: calendar)

        XCTAssertTrue(schedule.isQuiet(at: Date(timeIntervalSince1970: 2 * 3600)))
        XCTAssertFalse(schedule.isQuiet(at: Date(timeIntervalSince1970: 12 * 3600)))
    }
}
