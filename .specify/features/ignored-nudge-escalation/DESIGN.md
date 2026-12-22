# Design: ignored-nudge escalation

**Version:** 1.4 (phase 4 built)
**Date:** 2026-12-22
**Changes:** Phase 4 shipped: a critical dog still up after the first delay (`EscalationLadder.wiggleDelay`) swaps
its knock for a cross-legged shuffle and the "Really need to go out" line. (1.3: phase 3 shipped: the `marks` stage (raised leg, a puddle grown by `PuddleGrowth` to a 35% cap, staying
until clicked) and Polite mode, which renders `marks` as `sitsOnWindow`. (1.2: phase 2 shipped: window picking, the coordinate flip, stage placement and the paw trail are pure Core
functions; the app follows whatever window is in front. The sitting stage puts the bubble beside the dog. Found
and fixed: NSHostingView was resizing every dog panel. (1.1: phase 1, owner answers.)

## 1. Know why a nudge left

`OverlayController.dismiss(_:reason:)` is the single exit, for timeout, click, recall and the menu alike, and now
carries why:

```swift
public enum DismissReason: Sendable { case clicked, timedOut, recalled, menu }
```

The overlay hands the reason straight to `Escalations.left`; no separate observer was needed.

Only `.timedOut` starts or advances a ladder. `.clicked` and `.recalled` end one. `.menu` (the owner chose
"Dismiss") ends it too: that is an answer, not neglect.

Critical nudges never time out. For them "ignored" will mean "still on screen after the first step's delay"; in
phase 4 that adds the wiggle rather than bringing the dog back.

## 2. The ladder (Core, Foundation only, tested on Linux)

As built in phase 1:

```swift
public enum EscalationStage: Int, Comparable { case returns = 1, pawPrints, sitsOnWindow, marks }
public struct Escalation { let count: Int; let stage: EscalationStage; var line: String }  // on Nudge
public struct EscalationLadder {                 // delays from config.escalationMinutes
    init(delays: [TimeInterval], lastStage: EscalationStage)
    func next(after nudge: Nudge) -> EscalationStep?
}
public struct Escalations {                      // the returns waiting to happen
    mutating func left(_ nudge: Nudge, reason: DismissReason) -> ReturnTicket?
    mutating func due(_ token: Int, quiet: any QuietPolicy, at: Date) -> ReturnDue  // present / wait / gone
    mutating func presented(_ nudge: Nudge)       // a fresh nudge with the same id replaces a waiting return
    mutating func forget(id: String)              // recall
}
```

- The return count drives the stage: return 1 is `returns`, 2 `pawPrints`, 3 `sitsOnWindow`, 4 `marks`, capped by
  `lastStage` (the highest stage the app can draw yet; `.returns` in phase 1) and by urgency (`high` stops at
  `sitsOnWindow`). So in phase 1 the dog comes back four times, each with a cheekier `line`, and later phases
  only raise `lastStage`.
- `low` and opted-out nudges don't escalate; `critical` doesn't either until phase 4 gives it the wiggle.
- `OverlayController` owns the timers (`Task.sleep`) and calls `Escalations`; everything it decides is in Core and
  tested with `FixedQuiet`.
- A returning nudge goes straight to the overlay, so `RepeatPolicy` never sees it.
- If `QuietPolicy.isQuiet` is true when a return comes due (and the nudge isn't `high`), it waits
  `Escalations.quietRecheck` (60 s) and asks again. agy's presence-based policy plugs in here unchanged.

New request field: `"escalate": Bool?` in `NudgeRequest`; absent means the urgency's default.

## 3. Finding the frontmost window (app target)

```swift
@MainActor enum FrontWindowLocator {
    static func frame() -> NSRect?   // in AppKit screen coordinates
}
// Core, pure and tested: FrontWindowPicker.pick, ScreenGeometry.appKitRect(fromCG:primaryHeight:),
// StagePlacement.dogFrame(stage:window:dogSize:visible:), PawTrail.steps(across:stopBefore:spacing:)
```

Built this way in phase 2. Core imports CoreGraphics only where it exists (`#if canImport`), for `CGRect`'s
geometry on macOS; Linux Foundation has it built in.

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
| `marks` | The dog stands at the window's lower edge, lifts a leg, and a translucent puddle spreads from under it over about 60 s, capped at 35% of the window's area. Stays until clicked. | puddle panel over the window, click-through; dog panel clickable |
| wiggle (critical) | After the first delay, the knock becomes a cross-legged shuffle (front legs crossed, quick side-to-side steps) with "Really need to go out. Like, now." Any pose. | existing |

- Every panel except the dog's sets `ignoresMouseEvents = true`. Nothing ever takes clicks or keys away from the
  owner's window, so no stage can block work.
- **Polite mode** (phase 3, built): a paw-menu toggle, remembered across restarts, that renders `marks` as
  `sitsOnWindow` (`EscalationStage.rendered(polite:)`). Off by default and never switched on automatically. It applies from the next dog: a dog already on screen keeps its stage. A
  lying-down pose would be a nicer gentle stage; sitting is what shipped.
- The `marks` dog stays until clicked (`EscalationStage.displaySeconds(otherwise:)`), as the owner first asked:
  "slowly cover ... until acknowledged". The puddle grows over 60 s and fades out over half a second on dismiss.
- Acknowledging is clicking the dog, or "Acknowledge" in the paw menu (useful when the dog is behind something).
  No global key monitor: that would need Accessibility permission.
- The window is re-sampled every second while a stage is up. If it moves, the overlay follows; if another app
  comes to the front, the dog follows that window instead (it is after *you*, not the window); with no window it
  goes back to the corner.
- The sitting stage lays the bubble beside the dog (a 560×200 panel) rather than above it, because a window near
  the top of the screen leaves no room above its title bar for a stacked bubble.
- Every overlay uses `FixedHostingView`: by default `NSHostingView` grows its window to the content's ideal
  height while keeping the top edge, which had been pushing every dog (even the corner one) about 90 pt lower
  than placed.
- Reduce Motion: no growing or walking; the stage appears in its final state.

## 5. Phasing (complexity points)

| Phase | Work | Points |
|---|---|---|
| 1 | `DismissReason`, `Escalations` and ladder in Core with tests; `returns` stage (done) | 3 |
| 2 | `FrontWindowLocator` and geometry; `pawPrints` and `sitsOnWindow` (done) | 5 |
| 3 | `marks` (puddle panel, growth, cap, fade) and Polite mode (done) | 5 |
| 4 | Critical wiggle (done) | 3 |

Each phase is its own PR and is useful on its own.

## 6. Coordination

- agy (quiet hours / presence): the ladder only calls `QuietPolicy.isQuiet`. When agy's policy lands, the
  overlay is given it in place of `QuietSchedule`; nothing else changes.
- phlegyas recalls approval nudges by id; recall already ends the ladder.
- ClarusRelay's `nudgehound` channel sends `normal` only if its urgency map says so (it maps `info` to `low`), so
  most `notify` traffic won't escalate unless the owner changes that map.
