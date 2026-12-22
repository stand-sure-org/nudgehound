# Design: ignored-nudge escalation

**Version:** 1.0 (draft for review)
**Date:** 2026-12-22
**Changes:** First draft. See DECISION.md for scope and the questions still open.

## 1. Know why a nudge left

`OverlayController.dismiss(_:)` is the single exit today, for timeout, click, recall and the menu alike. Give it a
reason, and report it:

```swift
public enum DismissReason: Sendable { case clicked, timedOut, recalled, menu }

public protocol NudgeOutcomeObserver: Sendable {          // new, Core
    func nudgeLeft(_ nudge: Nudge, reason: DismissReason, at date: Date)
}
```

Only `.timedOut` starts or advances a ladder. `.clicked` and `.recalled` end one. `.menu` (the owner chose
"Dismiss") ends it too: that is an answer, not neglect.

Critical nudges never time out. For them "ignored" means "still on screen after the first step's delay"; the
ladder then adds the wiggle rather than bringing the dog back.

## 2. The ladder (Core, Foundation only, tested on Linux)

```swift
public enum EscalationStage: Int, Sendable, Comparable {
    case none, returns, pawPrints, sitsOnWindow, marks
}

public struct EscalationLadder: Sendable {
    public init(delays: [TimeInterval], lastStage: EscalationStage)
    public func next(after stage: EscalationStage, for urgency: Urgency) -> (EscalationStage, TimeInterval)?
}

public final class Escalator: NudgeOutcomeObserver {     // owns timers through an injected scheduler
    init(ladder: EscalationLadder, quiet: QuietPolicy, clock: NudgeClock,
         scheduler: EscalationScheduler, sink: EscalatingSink)
}

public protocol EscalatingSink: NudgeSink {
    func present(_ nudge: Nudge, stage: EscalationStage)
}
```

- `next` caps high and critical at `sitsOnWindow` (no puddle) and returns `nil` for `low` or an opted-out request.
- The `Escalator` keeps, per nudge id (or a generated key when the nudge has no id), the stage reached and the
  due time. A timed-out nudge is re-presented through the sink at the next stage when its delay passes.
- Re-presenting skips `RepeatPolicy`: it is the same nudge coming back, not a new request.
- If `QuietPolicy.isQuiet` is true when a step comes due, the step waits until it isn't. agy's presence-based
  policy plugs in here unchanged.
- `EscalationScheduler` is a protocol with a fake in tests, so the whole ladder is tested with a fake clock: timed
  out three times reaches `sitsOnWindow`; clicked at stage 2 ends; recalled mid-wait never comes back; quiet hours
  delay a step; high stops before `marks`.
- An approval test records a full ladder run as text (stage, time, reason), matching the existing approval tests.

New request field: `"escalate": Bool?` in `NudgeRequest`; absent means the urgency's default.

## 3. Finding the frontmost window (app target)

```swift
@MainActor enum FrontWindowLocator {
    static func frame() -> NSRect?   // in AppKit screen coordinates
}
```

- `CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)`, filter to
  `kCGWindowLayer == 0` and `kCGWindowOwnerPID == NSWorkspace.shared.frontmostApplication?.processIdentifier`,
  take the first (front-to-back order).
- Window *bounds* need no permission. Titles would need Screen Recording; we never read them.
- CG bounds are top-left origin; AppKit is bottom-left. The flip is a pure function in Core
  (`ScreenGeometry.appKitRect(fromCG:primaryHeight:)`) so it is unit-tested.
- `nil` when the frontmost app is NudgeHound, has no on-screen window, or the window is smaller than the dog. The
  stage then falls back to the corner, as today.

## 4. The stages (app target)

All are drawn in SwiftUI shapes, original art, like the dog.

| Stage | What happens | Panel |
|---|---|---|
| `returns` | The dog comes back to the corner with "Still here…" before the message. | existing |
| `pawPrints` | A trail of paw prints crosses the window, then the dog arrives at its bottom edge. | prints panel over the window, click-through |
| `sitsOnWindow` | The dog sits on the window's title bar, tail wagging, and the bubble points down. | dog panel placed by the window frame |
| `marks` | The dog walks to the window's lower edge, lifts a leg, and a translucent puddle spreads from the corner over about 60 s, capped at 35% of the window's area. | puddle panel over the window, click-through; dog panel clickable |
| wiggle (critical, any stage) | Cross-legged dance by the door, from the existing door pose and bounce. | existing |

- Every panel except the dog's sets `ignoresMouseEvents = true`. Nothing ever takes clicks or keys away from the
  owner's window, so no stage can block work.
- Acknowledging is clicking the dog, or "Acknowledge" in the paw menu (useful when the dog is behind something).
  No global key monitor: that would need Accessibility permission.
- The window is re-sampled every second while a stage is up. If it moves, the overlay follows; if it closes, the
  overlay fades and the dog goes back to the corner.
- Reduce Motion: no growing or walking; the stage appears in its final state.

## 5. Phasing (complexity points)

| Phase | Work | Points |
|---|---|---|
| 1 | `DismissReason`, outcome observer, `Escalator` and ladder in Core with tests; `returns` stage | 3 |
| 2 | `FrontWindowLocator` and geometry; `pawPrints` and `sitsOnWindow` | 5 |
| 3 | `marks` (puddle panel, growth, cap, fade) | 5 |
| 4 | Critical wiggle | 3 |

Each phase is its own PR and is useful on its own.

## 6. Coordination

- agy (quiet hours / presence): the ladder only calls `QuietPolicy.isQuiet`. When agy's policy lands, the
  `Escalator` is built with it; nothing else changes.
- phlegyas recalls approval nudges by id; recall already ends the ladder.
- ClarusRelay's `nudgehound` channel sends `normal` only if its urgency map says so (it maps `info` to `low`), so
  most `notify` traffic won't escalate unless the owner changes that map.
