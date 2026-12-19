import Foundation

public struct TokenGate: Sendable {
    private static let scheme = "Bearer "
    private let expected: [UInt8]

    public init(token: String) {
        self.expected = Array(token.utf8)
    }

    public func allows(authorization header: String?) -> Bool {
        guard let header, header.hasPrefix(Self.scheme) else {
            return false
        }
        return self.matches(Array(header.dropFirst(Self.scheme.count).utf8))
    }

    private func matches(_ presented: [UInt8]) -> Bool {
        guard !self.expected.isEmpty, presented.count == self.expected.count else {
            return false
        }
        var difference: UInt8 = 0
        for index in self.expected.indices {
            difference |= self.expected[index] ^ presented[index]
        }
        return difference == 0
    }
}
