import Foundation
import NudgeHoundCore

enum TestServices {
    static func make(sink: RecordingSink, quiet: Bool = false) -> NudgeService {
        NudgeService(
            validator: NudgeValidator(),
            quiet: FixedQuiet(quiet: quiet),
            clock: FixedClock(date: Date(timeIntervalSince1970: 0)),
            sink: sink
        )
    }
}
