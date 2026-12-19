import Foundation

public protocol NudgeValidating: Sendable {
    func validate(_ request: NudgeRequest, source: NudgeSource) -> Result<Nudge, NudgeRejection>
    func validateRecall(_ raw: String) -> Result<String, NudgeRejection>
}
