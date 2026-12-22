import Foundation

public struct NudgeValidator: NudgeValidating {
    public static let maxMessageLength = 140
    public static let maxCallerLength = 40
    public static let maxIdLength = 64

    private let links = LinkParser()

    public init() {}

    public func validate(_ request: NudgeRequest, source: NudgeSource) -> Result<Nudge, NudgeRejection> {
        var problems: [NudgeProblem] = []
        let kind = self.parseKind(request.kind, into: &problems)
        let urgency = self.parseUrgency(request.urgency, into: &problems)
        let message = self.parseMessage(request.message, into: &problems)
        let caller = self.parseCaller(request.source, into: &problems)
        let id = self.parseId(request.id, into: &problems)
        let link = self.links.parse(request.link, into: &problems)
        guard let kind, let urgency, problems.isEmpty else {
            return .failure(NudgeRejection(problems: problems))
        }
        let pose = self.parsePose(request.pose)
        let nudge = Nudge(
            kind: kind,
            message: message ?? kind.defaultMessage,
            urgency: urgency,
            source: source,
            caller: caller,
            pose: pose,
            id: id,
            link: link,
            escalate: request.escalate
        )
        return .success(nudge)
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

    public func validateRecall(_ raw: String) -> Result<String, NudgeRejection> {
        var problems: [NudgeProblem] = []
        guard let id = self.parseId(raw, into: &problems) else {
            return .failure(NudgeRejection(problems: problems.isEmpty ? [.emptyRecall] : problems))
        }
        return .success(id)
    }

    private func parseId(_ raw: String?, into problems: inout [NudgeProblem]) -> String? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            return nil
        }
        guard trimmed.count <= Self.maxIdLength else {
            problems.append(.idTooLong(trimmed.count))
            return nil
        }
        return trimmed
    }

    private func parseCaller(_ raw: String?, into problems: inout [NudgeProblem]) -> String? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            return nil
        }
        guard trimmed.count <= Self.maxCallerLength else {
            problems.append(.sourceTooLong(trimmed.count))
            return nil
        }
        return trimmed
    }

    private func parsePose(_ raw: String?) -> NudgePose? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        return NudgePose(rawValue: trimmed)
    }
}
