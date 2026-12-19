import Foundation

public struct QuietSchedule: QuietPolicy {
    private let hours: QuietHours?
    private let snooze: Snooze
    private let calendar: Calendar

    public init(hours: QuietHours?, snooze: Snooze, calendar: Calendar = .current) {
        self.hours = hours
        self.snooze = snooze
        self.calendar = calendar
    }

    public func isQuiet(at date: Date) -> Bool {
        if self.snooze.isActive(at: date) {
            return true
        }
        return self.hours?.contains(date, calendar: self.calendar) ?? false
    }
}
