import Foundation
import NudgeHoundCore

enum TestServices {
    static func make(
        sink: RecordingSink,
        quiet: Bool = false,
        repeats: RecentNudges = RecentNudges(window: 60)
    ) -> NudgeService {
        NudgeService(
            validator: NudgeValidator(),
            quiet: FixedQuiet(quiet: quiet),
            repeats: repeats,
            clock: FixedClock(date: Date(timeIntervalSince1970: 0)),
            sink: sink
        )
    }
}
