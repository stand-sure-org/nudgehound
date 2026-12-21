import Foundation

public struct FileFacts: Equatable, Sendable {
    public let pathExtensions: [String]
    public let exists: Bool
    public let isDirectory: Bool
    public let isPackage: Bool
    public let isExecutable: Bool
    public let typeMightRunCode: Bool?

    public init(
        pathExtensions: [String],
        exists: Bool,
        isDirectory: Bool = false,
        isPackage: Bool = false,
        isExecutable: Bool = false,
        typeMightRunCode: Bool?
    ) {
        self.pathExtensions = pathExtensions
        self.exists = exists
        self.isDirectory = isDirectory
        self.isPackage = isPackage
        self.isExecutable = isExecutable
        self.typeMightRunCode = typeMightRunCode
    }
}
