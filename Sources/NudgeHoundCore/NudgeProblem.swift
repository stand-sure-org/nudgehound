import Foundation

public enum NudgeProblem: Equatable, Sendable, CustomStringConvertible {
    case missingKind
    case unknownKind(String)
    case unknownUrgency(String)
    case emptyMessage
    case messageTooLong(Int)
    case malformedJSON

    public var description: String {
        switch self {
        case .missingKind: "kind is required: use one of \(Self.kindList)"
        case let .unknownKind(value): "unknown kind '\(value)': use one of \(Self.kindList)"
        case let .unknownUrgency(value): "unknown urgency '\(value)': use low, normal or high"
        case .emptyMessage: "message must not be blank"
        case let .messageTooLong(count): "message has \(count) characters; the limit is \(NudgeValidator.maxMessageLength)"
        case .malformedJSON: "body must be a JSON object with kind, and optionally message and urgency"
        }
    }

    private static var kindList: String {
        NudgeKind.allCases.map(\.rawValue).joined(separator: ", ")
    }
}
