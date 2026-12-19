import Foundation

public enum NudgeKind: String, CaseIterable, Codable, Sendable {
    case eat
    case takeBreak = "break"
    case suspicious
    case attention

    public var defaultMessage: String {
        switch self {
        case .eat: "Your stomach growled. I heard it. Snack time?"
        case .takeBreak: "Walkies? You've been sitting a long time."
        case .suspicious: "*sniff sniff* Something smells off."
        case .attention: "Woof! Something needs you."
        }
    }
}
