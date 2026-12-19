import Foundation
import NudgeHoundCore
import XCTest

final class QuietHoursTests: XCTestCase {
    private let overnight = QuietHours(start: TimeOfDay(hour: 22, minute: 0), end: TimeOfDay(hour: 7, minute: 0))

    func testOvernightWindowWrapsMidnight() {
        XCTAssertTrue(self.overnight.contains(minuteOfDay: 22 * 60))
        XCTAssertTrue(self.overnight.contains(minuteOfDay: 23 * 60 + 30))
        XCTAssertTrue(self.overnight.contains(minuteOfDay: 6 * 60 + 59))
        XCTAssertFalse(self.overnight.contains(minuteOfDay: 7 * 60))
        XCTAssertFalse(self.overnight.contains(minuteOfDay: 12 * 60))
    }

    func testDaytimeWindow() {
        let lunch = QuietHours(start: TimeOfDay(hour: 12, minute: 0), end: TimeOfDay(hour: 13, minute: 0))

        XCTAssertTrue(lunch.contains(minuteOfDay: 12 * 60 + 30))
        XCTAssertFalse(lunch.contains(minuteOfDay: 13 * 60))
        XCTAssertFalse(lunch.contains(minuteOfDay: 11 * 60 + 59))
    }

    func testEqualStartAndEndIsNeverQuiet() {
        let none = QuietHours(start: TimeOfDay(hour: 9, minute: 0), end: TimeOfDay(hour: 9, minute: 0))

        XCTAssertFalse(none.contains(minuteOfDay: 9 * 60))
    }

    func testUsesTheCalendarTimeOfDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let lateEvening = Date(timeIntervalSince1970: 23 * 3600)

        XCTAssertTrue(self.overnight.contains(lateEvening, calendar: calendar))
    }

    func testTimeOfDayReadsAndWritesHoursAndMinutes() throws {
        let decoded = try JSONDecoder().decode([TimeOfDay].self, from: Data(#"["07:05"]"#.utf8))

        XCTAssertEqual(decoded, [TimeOfDay(hour: 7, minute: 5)])
        XCTAssertEqual(String(decoding: try JSONEncoder().encode(decoded), as: UTF8.self), #"["07:05"]"#)
    }

    func testTimeOfDayRejectsNonsense() {
        XCTAssertNil(TimeOfDay.parse("25:00"))
        XCTAssertNil(TimeOfDay.parse("7"))
        XCTAssertNil(TimeOfDay.parse("aa:bb"))
        XCTAssertThrowsError(try JSONDecoder().decode([TimeOfDay].self, from: Data(#"["24:00"]"#.utf8)))
    }
}
