import Foundation

public protocol QuietPolicy: Sendable {
    func isQuiet(at date: Date) -> Bool
}
