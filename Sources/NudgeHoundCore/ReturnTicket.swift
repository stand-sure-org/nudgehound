import Foundation

public struct ReturnTicket: Equatable, Sendable {
    public let token: Int
    public let delay: TimeInterval
}
