import Foundation
import NudgeHoundCore

struct FixedClock: NudgeClock {
    let date: Date

    func now() -> Date {
        self.date
    }
}
