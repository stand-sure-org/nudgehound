import Foundation

public protocol RepeatPolicy: Sendable {
    func admits(_ nudge: Nudge, at date: Date) -> Bool
}
