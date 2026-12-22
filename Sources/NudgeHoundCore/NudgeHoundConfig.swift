import Foundation

public struct NudgeHoundConfig: Codable, Equatable, Sendable {
    public static let defaultPort = 47823
    public static let minimumTokenLength = 16

    public var port: Int
    public var token: String
    public var quietHours: QuietHours?
    public var dropFolder: String?
    public var escalationMinutes: [Double]?

    public init(
        port: Int = NudgeHoundConfig.defaultPort,
        token: String,
        quietHours: QuietHours? = nil,
        dropFolder: String? = nil,
        escalationMinutes: [Double]? = nil
    ) {
        self.port = port
        self.token = token
        self.quietHours = quietHours
        self.dropFolder = dropFolder
        self.escalationMinutes = escalationMinutes
    }

    public var escalationDelays: [TimeInterval] {
        self.escalationMinutes.map { $0.map { $0 * 60 } } ?? EscalationLadder.defaultDelays
    }

    public static func fresh(token: String) -> NudgeHoundConfig {
        NudgeHoundConfig(
            token: token,
            quietHours: QuietHours(start: TimeOfDay(hour: 22, minute: 0), end: TimeOfDay(hour: 7, minute: 0))
        )
    }

    public func validate() throws {
        guard (1024...65535).contains(self.port) else {
            throw ConfigProblem.portOutOfRange(self.port)
        }
        guard self.token.count >= Self.minimumTokenLength else {
            throw ConfigProblem.tokenTooShort(self.token.count)
        }
        guard self.escalationMinutes?.allSatisfy({ $0 > 0 }) ?? true else {
            throw ConfigProblem.escalationMinutesNotPositive
        }
    }
}
