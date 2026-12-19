import Foundation

public struct ConfigStore: Sendable {
    public let directory: URL

    public init(directory: URL) {
        self.directory = directory
    }

    public var file: URL {
        self.directory.appendingPathComponent("config.json")
    }

    public func loadOrCreate() throws -> NudgeHoundConfig {
        if FileManager.default.fileExists(atPath: self.file.path) {
            return try self.load()
        }
        let config = NudgeHoundConfig.fresh(token: TokenGenerator.make())
        try self.save(config)
        return config
    }

    public func load() throws -> NudgeHoundConfig {
        let config = try JSONDecoder().decode(NudgeHoundConfig.self, from: Data(contentsOf: self.file))
        try config.validate()
        return config
    }

    public func save(_ config: NudgeHoundConfig) throws {
        try FileManager.default.createDirectory(at: self.directory, withIntermediateDirectories: true)
        try Self.encode(config).write(to: self.file, options: .atomic)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: self.file.path)
    }

    public func dropFolder(for config: NudgeHoundConfig) -> DropFolder {
        guard let path = config.dropFolder else {
            return DropFolder(inbox: self.directory.appendingPathComponent("drop", isDirectory: true))
        }
        return DropFolder(inbox: URL(fileURLWithPath: NSString(string: path).expandingTildeInPath, isDirectory: true))
    }

    public static func encode(_ config: NudgeHoundConfig) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(config)
    }
}
