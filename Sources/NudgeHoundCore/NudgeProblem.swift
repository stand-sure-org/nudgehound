import Foundation

public enum NudgeProblem: Equatable, Sendable, CustomStringConvertible {
    case missingKind
    case unknownKind(String)
    case unknownUrgency(String)
    case emptyMessage
    case messageTooLong(Int)
    case sourceTooLong(Int)
    case idTooLong(Int)
    case emptyRecall
    case linkTooLong(Int)
    case unsupportedLink
    case malformedJSON

    public var description: String {
        switch self {
        case .missingKind: "kind is required: use one of \(Self.kindList)"
        case let .unknownKind(value): "unknown kind '\(value)': use one of \(Self.kindList)"
        case let .unknownUrgency(value): "unknown urgency '\(value)': use one of \(Self.urgencyList)"
        case .emptyMessage: "message must not be blank"
        case let .messageTooLong(count): "message has \(count) characters; the limit is \(NudgeValidator.maxMessageLength)"
        case let .sourceTooLong(count): "source has \(count) characters; the limit is \(NudgeValidator.maxCallerLength)"
        case let .idTooLong(count): "id has \(count) characters; the limit is \(NudgeValidator.maxIdLength)"
        case .emptyRecall: "recall must name the id of a nudge"
        case let .linkTooLong(count): "link has \(count) characters; the limit is \(LinkParser.maxLength)"
        case .unsupportedLink: "link must be an http or https URL with a host, a local file URL, or an absolute path"
        case .malformedJSON: "body must be a JSON object with kind (and optionally message, urgency, source, pose, id, link) or with recall"
        }
    }

    private static var kindList: String {
        NudgeKind.allCases.map(\.rawValue).joined(separator: ", ")
    }

    private static var urgencyList: String {
        Urgency.allCases.map(\.rawValue).joined(separator: ", ")
    }
}
