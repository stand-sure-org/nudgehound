# Working in this repo

- Swift package, macOS 14 or later. Build and test from the repo root: `swift build --build-tests` then
  `swift test --skip-build`. `scripts/make-app.sh` wraps the release build in `build/NudgeHound.app`.
- `NudgeHoundCore` is plain Foundation and also builds and tests on Linux (CI runs it in the `swift:6.1-noble`
  container). Keep AppKit, SwiftUI and Network out of it. The `NudgeHound` app target exists only on macOS.
- Warnings are errors in every configuration (`-warnings-as-errors` in Package.swift). Swift 6 language mode.
- One type per file. Methods short enough to fit in your head, about a screen at most. If code needs a comment,
  extract a method with a name that says it instead.
- Use explicit `self.` for instance members, carried over from the `this.` convention in this owner's C# repos.
- Service pattern: `NudgeService` takes an injected validator, quiet policy, clock and sink. It validates, returns
  the rejection if invalid, otherwise calls the sink and adapts the result to a `NudgeOutcome`. New triggers
  (plugins later) call `NudgeService.submit` with their own `NudgeSource`; they don't reach the overlay directly.
- Approval tests: `Tests/NudgeHoundCoreTests/Approved/*.approved.txt`. A mismatch writes `*.received.txt` beside it
  and prints it in the failure. Never edit an approved file without reading the received diff.
- No CI test may call the network or open a socket. The HTTP handler and parser are tested in memory.
- Failing merge checks are fixed in the same PR.
- The dog is original art drawn in SwiftUI shapes. Don't add known characters or third-party artwork.
- The name and the dog are covered by TRADEMARKS.md, not by the MIT license.
