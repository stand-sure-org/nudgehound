import Foundation

public struct DropFolder: Sendable {
    public let inbox: URL

    public init(inbox: URL) {
        self.inbox = inbox
    }

    public var done: URL {
        self.inbox.appendingPathComponent("done", isDirectory: true)
    }

    public var rejected: URL {
        self.inbox.appendingPathComponent("rejected", isDirectory: true)
    }

    public func prepare() throws {
        for directory in [self.inbox, self.done, self.rejected] {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
    }

    public func pendingFiles() throws -> [URL] {
        try FileManager.default.contentsOfDirectory(atPath: self.inbox.path)
            .filter { $0.hasSuffix(".json") && !$0.hasPrefix(".") }
            .sorted()
            .map { self.inbox.appendingPathComponent($0) }
    }
}
