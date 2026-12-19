import Foundation

public struct NudgeService: Sendable {
    private let validator: any NudgeValidating
    private let quiet: any QuietPolicy
    private let repeats: any RepeatPolicy
    private let clock: any NudgeClock
    private let sink: any NudgeSink

    public init(
        validator: any NudgeValidating,
        quiet: any QuietPolicy,
        repeats: any RepeatPolicy,
        clock: any NudgeClock,
        sink: any NudgeSink
    ) {
        self.validator = validator
        self.quiet = quiet
        self.repeats = repeats
        self.clock = clock
        self.sink = sink
    }

    public func submit(_ request: NudgeRequest, source: NudgeSource) -> NudgeOutcome {
        switch self.validator.validate(request, source: source) {
        case let .failure(rejection):
            return .rejected(rejection.problems)
        case let .success(nudge):
            return self.deliver(nudge)
        }
    }

    private func deliver(_ nudge: Nudge) -> NudgeOutcome {
        let now = self.clock.now()
        if self.quiet.isQuiet(at: now) && !nudge.urgency.breaksQuietHours {
            return .quiet(nudge)
        }
        if self.isRepeat(nudge, at: now) {
            return .duplicate(nudge)
        }
        self.sink.present(nudge)
        return .shown(nudge)
    }

    private func isRepeat(_ nudge: Nudge, at now: Date) -> Bool {
        nudge.source != .menu && !self.repeats.admits(nudge, at: now)
    }
}
