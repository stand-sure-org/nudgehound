# Decision: escalate a nudge that is ignored

**Version:** 1.0 (draft for review)
**Date:** 2026-12-22

## Use case

A nudge that times out without a click has done nothing. Today the dog walks off and the nudge is gone. For the
nudges that matter (a build that needs a look, a break that keeps being skipped) the owner wants the dog to come
back and get steadily harder to ignore, in a way that is funny rather than punishing.

## Value

- Fewer missed nudges without raising every nudge's urgency up front.
- Personality: escalation is where the dog acts like a dog, which is the point of the app.

## Scope

In:

- Knowing *why* a nudge left the screen (clicked, timed out, recalled, dismissed from the menu).
- A ladder in Core: an ignored nudge comes back after a delay, one stage worse, up to a last stage.
- Stages that act on the frontmost window: paw prints across it, the dog sitting on its title bar, and at the top
  "marking" it, a puddle that spreads slowly over part of the window.
- A "needs to go out" wiggle built from the existing door pose.

Out:

- Anything that blocks input to other apps or needs Accessibility or Screen Recording permission.
- Activity detection (is the person here). That is agy's quiet-hours work; this ladder consumes its signal.
- Persisting the ladder across restarts. The queue is in memory today and stays so.

## Decisions already made

- Click on the dog at any stage acknowledges: it opens the link if there is one and ends the ladder.
- Recall by id ends the ladder.
- The puddle never covers the whole window, is click-through, and fades on acknowledge.
- High and critical nudges skip the puddle: they are already persistent and knock. The puddle is for the
  ignorable ones.
- Timers pause while quiet hours (or agy's presence signal) say the person isn't here.

## Open for the owner

1. Default on or off? Proposal: on for `normal`, off for `low`; a request can opt out with `"escalate": false`.
2. Timings. Proposal: back after 2, 5, then 10 minutes; at most four returns.
3. Is the puddle in the default ladder, or behind a setting (`"escalation": {"marking": true}`)?
