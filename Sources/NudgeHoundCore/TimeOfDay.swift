import Foundation

public struct TimeOfDay: Codable, Equatable, Sendable {
    public let hour: Int
    public let minute: Int

    public init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let parsed = Self.parse(text) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "expected HH:mm, got '\(text)'")
        }
        self = parsed
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(self.text)
    }

    public var minutesSinceMidnight: Int {
        self.hour * 60 + self.minute
    }

    public var text: String {
        "\(Self.twoDigits(self.hour)):\(Self.twoDigits(self.minute))"
    }

    public static func parse(_ text: String) -> TimeOfDay? {
        let parts = text.split(separator: ":")
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1]) else {
            return nil
        }
        guard (0..<24).contains(hour), (0..<60).contains(minute) else {
            return nil
        }
        return TimeOfDay(hour: hour, minute: minute)
    }

    private static func twoDigits(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}
