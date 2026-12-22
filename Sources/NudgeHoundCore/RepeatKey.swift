import Foundation

struct RepeatKey: Hashable {
    let kind: NudgeKind
    let message: String
    let urgency: Urgency
    let id: String?

    init(_ nudge: Nudge) {
        self.kind = nudge.kind
        self.message = nudge.message
        self.urgency = nudge.urgency
        self.id = nudge.id
    }
}
