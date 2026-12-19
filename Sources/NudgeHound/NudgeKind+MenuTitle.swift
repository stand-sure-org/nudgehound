import NudgeHoundCore

extension NudgeKind {
    var menuTitle: String {
        switch self {
        case .eat: "Eat"
        case .takeBreak: "Take a break"
        case .suspicious: "Something's suspicious"
        case .attention: "Something needs you"
        }
    }
}
