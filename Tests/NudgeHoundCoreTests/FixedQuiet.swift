import Foundation
import NudgeHoundCore

struct FixedQuiet: QuietPolicy {
    let quiet: Bool

    func isQuiet(at date: Date) -> Bool {
        self.quiet
    }
}
