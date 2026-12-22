# Decision: escalate a nudge that is ignored

**Version:** 1.1 (owner answers)
**Date:** 2026-12-22
**Changes:** The three open questions are answered; screen sharing is a feature, not a risk.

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

## Owner answers (2026-12-22)

1. **Default:** on for `normal` and `high`, off for `low`. A request can opt out (or a `low` one opt in) with
   `"escalate": bool`. `critical` already stays until clicked and gets its own stage (the wiggle) in phase 4.
2. **Timings:** back after 2, 5, 10, then 10 minutes, four returns in all, one per stage. The delays are a
   config list (`escalationMinutes`), so they can be tuned without a rebuild.
3. **Puddle:** in the default ladder. A **Polite mode** menu toggle swaps it for a gentler last stage, but nothing
   turns Polite mode on automatically. Showing up on a screen share is a benefit: the pitch is that agents can be
   trusted with everything because the guardrails are built, and a cheeky dog in front of an audience says that
   (the EOD "you're salaried, go live your life" reminder landed well for the same reason).
