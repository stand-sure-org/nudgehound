import Foundation

public struct NudgeValidator: NudgeValidating {
    public static let maxMessageLength = 140

    public init() {}

    public func validate(_ request: NudgeRequest, source: NudgeSource) -> Result<Nudge, NudgeRejection> {
        var problems: [NudgeProblem] = []
        let kind = self.parseKind(request.kind, into: &problems)
        let urgency = self.parseUrgency(request.urgency, into: &problems)
        let message = self.parseMessage(request.message, into: &problems)
        guard let kind, let urgency, problems.isEmpty else {
            return .failure(NudgeRejection(problems: problems))
        }
        return .success(Nudge(kind: kind, message: message ?? kind.defaultMessage, urgency: urgency, source: source))
    }

    private func parseKind(_ raw: String?, into problems: inout [NudgeProblem]) -> NudgeKind? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            problems.append(.missingKind)
            return nil
        }
        guard let kind = NudgeKind(rawValue: trimmed.lowercased()) else {
            problems.append(.unknownKind(trimmed))
            return nil
        }
        return kind
    }

    private func parseUrgency(_ raw: String?, into problems: inout [NudgeProblem]) -> Urgency? {
        guard let raw else {
            return .normal
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let urgency = Urgency(rawValue: trimmed.lowercased()) else {
            problems.append(.unknownUrgency(trimmed))
            return nil
        }
        return urgency
    }

    private func parseMessage(_ raw: String?, into problems: inout [NudgeProblem]) -> String? {
        guard let raw else {
            return nil
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            problems.append(.emptyMessage)
            return nil
        }
        if trimmed.count > Self.maxMessageLength {
            problems.append(.messageTooLong(trimmed.count))
            return nil
        }
        return trimmed
    }
}
