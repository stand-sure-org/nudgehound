# NudgeHound™

**Stop leaving your coding agents waiting behind Focus mode.**

You start an agent, switch to something else, and come back twenty minutes later to find it stopped after one,
waiting for a yes. The notification did come. It slid in on another Space, and then it was gone.

NudgeHound sends a dog instead. It lives in your Mac's menu bar and walks onto your screen, over every app and every
Space, when something needs you: a decision, a failed deploy, lunch.

- **Hard to miss.** It shows over full-screen apps, Focus and Do Not Disturb, and it comes back if you ignore it.
- **Easy to call.** One local HTTP request or a JSON file in a folder. Scripts, cron jobs and coding agents can all
  fetch the dog.
- **Polite when you want.** It has quiet hours, a snooze, and a recall for when the thing is already handled.
- **Local only.** It listens on 127.0.0.1, asks for a token, and uses no cloud service.

To see the dog, [build and run it](#build-and-run-on-your-mac), then pick **Try: Eat** in the menu. To have it fetch you
for your agent, add the [Claude Code hook](#claude-code-hook).

> **Status: proof of concept.** You build it from source on a Mac. See [what's left](#whats-left) at the end. The
> [project page](https://standsure.io/nudgehound.html) has the short tour.

## How it works

```mermaid
flowchart LR
    curl[curl, scripts, agent hooks] -->|POST /nudge on 127.0.0.1| L[LoopbackListener]
    files[JSON file in the drop folder] --> W[DropFolderWatcher]
    menu[Menu bar: Try ...] --> S
    L --> H[NudgeHTTPHandler<br/>host, origin and token checks] --> S[NudgeService]
    W --> D[DropFolderScanner] --> S
    S -->|validate| V[NudgeValidator]
    S -->|quiet hours or snooze?| Q[QuietSchedule]
    S -->|show| O[OverlayController<br/>floating panel + SwiftUI dog]
```

Every trigger goes through `NudgeService`, so plugins can slot in later as one more source.

## Build and run on your Mac

You need Xcode or the Xcode command line tools with Swift 6 (`xcode-select --install`).

```sh
git clone https://github.com/stand-sure-org/nudgehound.git
cd nudgehound
swift test
swift run NudgeHound
```

A paw print appears in the menu bar. Open it and pick **Try: Eat** to see the dog. The menu also tries each
pose and the knock. With a menu-bar manager such as Hidden Bar, ⌘-drag the paw to where you want it once;
macOS remembers the spot across restarts.

To get a double-clickable app instead, run `scripts/make-app.sh` and open `build/NudgeHound.app`. Set
`NUDGEHOUND_SIGN_ID` to your Developer ID identity's SHA1 (`security find-identity -v -p codesigning`) and the
app is signed with it, with the hardened runtime and a timestamp. Without it the app is ad-hoc signed, as in
CI: it runs on your Mac, but macOS may forget privacy grants on every rebuild. Either way it won't open on
anyone else's Mac until it is notarized. NudgeHound needs no App ID or provisioning profile: it uses no
capability that requires one.

### Start at login (launchd)

`scripts/install-agent.sh` builds the app, copies it to `~/Applications/NudgeHound.app` and installs a launchd
agent with [pyxis](https://github.com/stand-sure-org/pyxis) from `packaging/nudgehound.pyxis.toml`. It
expects a pyxis checkout at `~/services/pyxis`; set `PYXIS_DIR` to use another one.

```sh
PYXIS_SIGN_ID=<sha1 from security find-identity -v -p codesigning> scripts/install-agent.sh
```

pyxis runs in existing-bundle mode: it doesn't wrap or sign the app, it checks that NudgeHound.app is signed
by team `WYDW5YU7D6` with bundle id `io.standsure.nudgehound`, then points launchd at the app's own binary.
Login Items then shows **NudgeHound** with the dog icon. The agent (`io.standsure.nudgehound`) starts at
login and after a crash, but stays quit when you pick **Quit** from the menu. Start it again with
`launchctl kickstart gui/$(id -u)/io.standsure.nudgehound`. Run the script again after pulling to update; it
signs the app with the same `PYXIS_SIGN_ID`. Once
launchd owns NudgeHound, start it only with `kickstart`, not by opening `build/NudgeHound.app` or
`~/Applications/NudgeHound.app`: a copy launchd didn't start holds the port, and the install script refuses to
run while one is up. Logs go
to `~/Library/Logs/NudgeHound/`.

`packaging/nudgehound-icon.png` is the SwiftUI dog itself, rendered with
`.build/debug/NudgeHound --render-icon packaging/nudgehound-icon.png`. `make-app.sh` turns it into the app's
`AppIcon.icns`.

## Send a nudge

On first run NudgeHound writes `~/Library/Application Support/NudgeHound/config.json` (mode 600) with a random
token, port 47823 and quiet hours of 22:00 to 07:00. **Copy curl example** in the menu puts a ready command on
your clipboard. Or use the helper script:

```sh
scripts/nudge.sh eat "Lunch? It's 2pm."
scripts/nudge.sh break
scripts/nudge.sh suspicious "The deploy log has a new error" high
scripts/nudge.sh attention "Claude Code needs you" high
scripts/nudge.sh attention "Card 42 needs your decision" high card
scripts/nudge.sh attention "The breaker is open" critical gate
scripts/nudge.sh attention "Weekly report is ready" normal card ~/Reports/week-51.pdf
```

The request body is JSON:

| Field     | Required | Values                                         |
|-----------|----------|------------------------------------------------|
| `kind`    | yes      | `eat`, `break`, `suspicious`, `attention`      |
| `message` | no       | up to 140 characters; each kind has a default  |
| `urgency` | no       | `low` (6 s), `normal` (10 s, default), `high` (20 s), `critical` (until clicked) |
| `source`  | no       | who is calling, up to 40 characters; shown as "from …" under the message |
| `pose`    | no       | `card`, `gate` or `door`; anything else falls back to the kind's own pose |
| `id`      | no       | your own name for this nudge, up to 64 characters, so you can recall it later |
| `link`    | no       | an `http`/`https` URL (plain `http` to any host is allowed), a local `file://` URL or an absolute path, up to 2048 characters; clicking the dog opens it |
| `escalate` | no      | `true` or `false`: whether the dog comes back if you ignore it. Default: yes for `normal` and `high`, no for `low` |

Unknown fields are ignored, so a client can send `source` or `pose` to an older NudgeHound without
breaking. `critical` is new, though: an older NudgeHound rejects it with a 422. An older NudgeHound also
ignores `link`, so its dog just leaves when clicked.

Replies: `202 {"status":"shown"}`, `202 {"status":"quiet"}` during quiet hours or a snooze,
`202 {"status":"duplicate"}` for a repeat, `422 {"status":"rejected","problems":[...]}`, `401` without the token,
`403` for a foreign `Host` or any `Origin` header. Click the dog to send it away early, or pick **Dismiss dog**
in the menu.

- **Quiet hours:** `high` and `critical` get through. Anything else is dropped, not saved for later.
- **Repeats:** the same kind, message, urgency and `id` within 60 seconds of one that was shown answers
  `duplicate` and the dog doesn't come again. `source`, `pose` and `link` don't count, so several callers
  sending the same text bring one dog. Give each distinct thing its own `id` and same-text nudges each get a
  dog, while a resend with the same `id` is still a repeat. Menu tries are never repeats.
- **Waiting line:** nudges wait their turn, most urgent first. At most 8 wait; past that the least urgent,
  newest one is dropped. So `shown` means "accepted into the line": while a critical dog waits for a click, a
  low nudge answered `shown` may never appear, and a resend inside 60 seconds still answers `duplicate`.
- **Links:** with a `link`, the bubble says "click to open" and names only the host (and port) or the file
  name, never the path, query or fragment. Clicking the dog opens the link and sends the dog away; **Dismiss
  dog** sends it away without opening anything. Any other scheme (`javascript:`, `ssh:`, app schemes, ...) is
  rejected with a 422.
- **Critical:** the dog jumps about in its corner in bursts of three, like a dog when someone knocks at the
  door, and stays until you click it or pick **Dismiss dog**. Don't resend a critical nudge while it's still up: a
  repeat more than 60 seconds later joins the line and comes straight back after the click.

- **Ignored dogs come back:** a `normal` or `high` dog that leaves on its own because nobody clicked it comes
  back after 2 minutes, then 5, then 10, then 10 again, each time with a cheekier line above the message. A
  click, **Dismiss dog** or a recall ends it, and so does a fresh nudge with the same `id`. A returning dog
  waits out quiet hours and snoozes unless it is `high`. Returns live in memory, so quitting NudgeHound drops
  them. `low` doesn't come back unless asked with `"escalate": true`. `critical` never leaves, so it never comes
  back; instead, still unclicked after the first delay (2 minutes), it stops knocking and does a cross-legged
  "really need to go out" shuffle. `"escalate": false` keeps it knocking.
  From the second return the dog goes to the window in front: paw prints walk across it to the dog waiting
  in its bottom corner, then the dog sits on its title bar, and on the last return it lifts a leg and a
  puddle spreads across the bottom of the window over a minute, never past 35% of it. That last dog stays
  until you click it; the puddle fades when you do. `high` dogs stop at sitting on the title bar, and so does
  everyone with **Polite mode (no puddle)** ticked in the paw menu (it applies from the next dog; one already
  on screen keeps its stage). The prints never take clicks, and NudgeHound
  reads only window positions, never titles or contents, so it needs no extra permission. With no suitable
  window in front, the dog stays in its corner. See
  `.specify/features/ignored-nudge-escalation/`.

### Recall a dog

Send `{"recall":"<id>"}` the same way, by POST or as a drop file, once the thing a nudge was about is handled
somewhere else. Any waiting nudge with that `id` is dropped, and the dog leaves if it is the one on screen. The
reply is `202 {"status":"recalled"}` whether or not a matching dog was found, and recall works during quiet
hours. That makes `critical` safe for things that can be answered elsewhere, such as an approval.

```sh
drop=~/Library/Application\ Support/NudgeHound/drop
printf '{"kind":"attention","urgency":"critical","pose":"door","id":"req-7f3"}' > /tmp/approval.json.tmp
mv /tmp/approval.json.tmp "$drop/approval.json"
# later, once the approval is answered elsewhere:
printf '{"recall":"req-7f3"}' > /tmp/recall.json.tmp
mv /tmp/recall.json.tmp "$drop/recall.json"
```

| Pose   | Looks like                       | Meant for                              |
|--------|----------------------------------|----------------------------------------|
| `card` | sitting with a card in its mouth | a request is waiting on your decision |
| `gate` | guarding, hackles up             | something tripped and is holding       |
| `door` | pawing at a closed door          | an approval is pending                 |

### Drop a file

Write a JSON file with the same body into `~/Library/Application Support/NudgeHound/drop/`. NudgeHound checks
the folder every second, then moves the file to `done/` or `rejected/`. Only names ending in `.json` are
picked up, so write to `something.json.tmp` and rename it when it's complete.

```sh
printf '{"kind":"break"}' > /tmp/stretch.json.tmp
mv /tmp/stretch.json.tmp ~/Library/Application\ Support/NudgeHound/drop/stretch.json
```

### Claude Code hook

Add this to `~/.claude/settings.json` so the dog comes when a Claude Code session is waiting on you:

```json
{
  "hooks": {
    "Notification": [
      {
        "hooks": [
          { "type": "command", "command": "/path/to/nudgehound/scripts/nudge.sh attention 'Claude Code needs you' high" }
        ]
      }
    ]
  }
}
```

## Settings

Edit `config.json` and restart NudgeHound.

```json
{
  "port" : 47823,
  "quietHours" : { "end" : "07:00", "start" : "22:00" },
  "token" : "…",
  "dropFolder" : "~/nudges",
  "escalationMinutes" : [2, 5, 10, 10]
}
```

Remove `quietHours` to turn them off. `dropFolder` is optional. `escalationMinutes` sets how long an ignored
dog waits before each return (default `[2, 5, 10, 10]`); `[]` turns returns off. The overlay ignores Focus and Do Not Disturb,
which is why NudgeHound keeps its own quiet hours and a **Snooze for an hour** menu item.

## Security notes

- The listener binds to 127.0.0.1 only, so nothing on your network can reach it.
- Every nudge needs the bearer token from `config.json`, which only your user can read.
- Requests with a `Host` other than `127.0.0.1:<port>` or `localhost:<port>`, or with any `Origin` header, are
  refused. That stops web pages, including DNS rebinding tricks, from fetching the dog.
- Bodies over 64 KB, chunked uploads and slow connections (5 s) are cut off.
- A `link` opens only when you click the dog. A file link is followed through symlinks first, then opened
  only if it is a plain document or folder. Anything that can run code (an app, an executable or script,
  `.command`, `.terminal`, `.workflow`, `.shortcut`, a disk image or installer package, a `.webloc` and the
  like), anything missing, and anything whose type macOS can't tell is shown in Finder instead. Nothing logs the link, but a drop file is kept whole in `done/`, so
  don't put a long-lived secret in it.

## What's left

- Plugins: a folder of executables that print a JSON nudge, run by NudgeHound on a schedule or on events.
  Each would call `NudgeService.submit` with its own source.
- Better dog art and more poses (walk-off animation, sleeping for quiet hours, chasing a squirrel once
  something calls for it).
- Settings in the menu instead of editing `config.json`.
- Notarization so the app can be shared (Developer ID signing is done).
- Decide whether to register the NudgeHound trademark ([TRADEMARKS.md](TRADEMARKS.md)).

Code is under the [MIT license](LICENSE). NudgeHound™ and the dog are covered by [TRADEMARKS.md](TRADEMARKS.md).
The menu and speech-bubble icons are Apple SF Symbols drawn by macOS at run time; none are bundled here.
