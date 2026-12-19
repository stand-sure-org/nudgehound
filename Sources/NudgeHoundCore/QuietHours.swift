import Foundation

public struct QuietHours: Codable, Equatable, Sendable {
    public let start: TimeOfDay
    public let end: TimeOfDay

    public init(start: TimeOfDay, end: TimeOfDay) {
        self.start = start
        self.end = end
    }

    public func contains(_ date: Date, calendar: Calendar) -> Bool {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return self.contains(minuteOfDay: (parts.hour ?? 0) * 60 + (parts.minute ?? 0))
    }

    public func contains(minuteOfDay minute: Int) -> Bool {
        let from = self.start.minutesSinceMidnight
        let to = self.end.minutesSinceMidnight
        if from == to {
            return false
        }
        if from < to {
            return minute >= from && minute < to
        }
        return minute >= from || minute < to
    }
}
