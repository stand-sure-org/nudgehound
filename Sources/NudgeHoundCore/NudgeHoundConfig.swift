import Foundation

public struct NudgeHoundConfig: Codable, Equatable, Sendable {
    public static let defaultPort = 47823
    public static let minimumTokenLength = 16

    public var port: Int
    public var token: String
    public var quietHours: QuietHours?
    public var dropFolder: String?

    public init(
        port: Int = NudgeHoundConfig.defaultPort,
        token: String,
        quietHours: QuietHours? = nil,
        dropFolder: String? = nil
    ) {
        self.port = port
        self.token = token
        self.quietHours = quietHours
        self.dropFolder = dropFolder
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
    }
}
