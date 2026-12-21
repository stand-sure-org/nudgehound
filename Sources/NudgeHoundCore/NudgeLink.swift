import Foundation

public struct NudgeLink: Equatable, Sendable {
    public let url: URL
    public let label: String

    public init(url: URL, label: String) {
        self.url = url
        self.label = label
    }

    public var isFile: Bool {
        self.url.isFileURL
    }
}
