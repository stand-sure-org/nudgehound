import Foundation

public protocol NudgeSink: Sendable {
    func present(_ nudge: Nudge)
    func recall(id: String)
}
