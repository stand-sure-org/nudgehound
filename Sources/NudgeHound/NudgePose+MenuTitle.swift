import NudgeHoundCore

extension NudgePose {
    var menuTitle: String {
        switch self {
        case .card: "Card in mouth"
        case .gate: "Guarding the gate"
        case .door: "Pawing at the door"
        }
    }
}
