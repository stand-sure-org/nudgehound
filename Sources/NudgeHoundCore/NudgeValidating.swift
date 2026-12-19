import Foundation

public protocol NudgeValidating: Sendable {
    func validate(_ request: NudgeRequest, source: NudgeSource) -> Result<Nudge, NudgeRejection>
}
