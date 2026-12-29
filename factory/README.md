# Software factory

The factory builds the cards on the
[project board](https://github.com/users/Nimlos/projects/1), one pull request per card.

## Start the factory

1. From the repo root, run `make factory up`. It starts the Python coordinator.
   Leave it running to watch the board. Ctrl-C stops it and its active workers.
2. On the board, move a card to **Ready**. Only the owner can do this: the PM skips a
   card that anyone else moved there.

The PM builds the card and merges its pull request. If the card needs you, it moves to
**Needs human**.

The factory runs on macOS and Linux. It runs the code it checks in a sandbox: macOS's
`sandbox-exec`, or `bubblewrap` on Linux (`sudo apt install bubblewrap socat`). On Linux,
the capture step needs a window server: with no display, as over SSH, `make factory up`
starts the PM under `xvfb-run`.

## Monitor work and give feedback

The coordinator waits one minute between board checks and also checks after
workers finish. Each successful check prints a local timestamp, active worker
count and running issue numbers. A failed check prints an error instead.
When a card is skipped, blocked, held or refused, the terminal shows the
reason once and repeats it when it changes or returns. For example,

```text
19:31:00  #118 skip (Ready) — not moved to Ready by the owner
19:31:00  Watching board | 0/3 workers active
19:32:45  #118 → In progress
19:32:45  #118 implement
19:32:45  Watching board | 1/3 workers active #118
```

Use `factory/bin/board queue` to see all current reasons again.

It uses the same board rules, capacity pauses and per-card locks as the CLI.
One coordinator can run per checkout. It spends no Claude tokens on polling,
status changes or starting workers.

In another terminal, run `factory/bin/board summary` for all local cards or
`factory/bin/board summary 12` for one. Run `factory/bin/pm --chat` for the
interactive Haiku PM. It can explain status and record your feedback. You can
also pipe feedback directly to `factory/bin/board feedback 12`. The coordinator
picks it up when the board allows it.

## Try the Producer in Codex

Open a dedicated owner session in this checkout and ask for `$producer briefing`.
Use `$producer blockers` for triage, `$producer next` for a reviewed batch,
`$producer roadmap` for the path to the next playable build and `$producer design`
for your next conversation with a lead. The session keeps a local handoff in
`factory/producer-plan.md`. Reopen the same checkout to pick it up. It runs on demand.
The coordinator and PM keep their existing permissions.

The following example makes no board changes. Substitute current Backlog IDs
and the code from review.

```sh
factory/bin/producer briefing
factory/bin/producer show 119
factory/bin/producer review 142 144
factory/bin/producer approve CODE 142 144
```

Reads use the factory account. The briefing counts board statuses and looks for
notes in the main checkout. Use the PM queue for exact worker eligibility.
The review checks open Backlog cards, implementer labels, nonempty briefs and
recorded dependencies. Put prerequisites first. External blockers, incomplete
dependency or label lists and unresolved Needs human prerequisites stop review.

To authorize a release, tell the Producer to release the specific reviewed batch
or run the approve command yourself with `--apply`. This uses the normal owner
`gh` login with project write access. The review code checks the project, ordered
cards, text, labels and open blockers. It confers no permissions. The tool checks
the whole batch and rereads each card before its move. GitHub updates are separate
and a concurrent edit can still race a move. On failure check the board and review
only the remaining cards. The coordinator can pick up each Ready card immediately.

## Control Claude usage

- Sonnet implements coder cards at medium effort. The third implementation round
  of an attempt uses Opus after two failed rounds. To use Opus from the start,
  add the issue number to `opus_coder_issues` in `factory/config.json`.
  Review stays on Sonnet. Verification stays on Haiku.
- Before a Claude worker starts, the loop totals recorded Claude runs for that
  card, including previous attempts and interrupted calls. The default
  `claude_card_budget` is 350,000 output tokens and USD 8 of reported
  API-equivalent cost. Subscription quota accounting may differ.
  The CLI receives the remaining dollar budget. Token totals are checked
  between calls, so one call can cross the threshold. Missing usage fields
  count as zero and the summary flags incomplete records. Chat and Codex
  usage are separate.
- A card that exhausts either budget needs human attention before another
  Claude call. To continue, raise the relevant limit in the config and give
  feedback. The limit applies to every card. Deleting a budget key disables
  that limit. Keep the run history for accounting.
- The coder runs Go checks and parses Python with `bash ../../factory/checks.sh --worker`.
  The independent gate still runs all checks, including gallery and factory sandbox tests.
  A coder can save a short `checkpoint.md` during implementation. A retry or
  resume in that round receives the latest captured checkpoint as context.
  The worktree remains the source of truth.

## UI comparisons for coder cards

Cards citing #114, #216–222, #224, `docs/ui/`, the Art Studio seven-screen
handoff or a UI title receive `factory/jobs/<issue>/round-<n>/ui-refs-*/references.md`.
Coder and verifier share the same index. Settings and Character use the
offline browser studies. The seven #224 screens use checksum-verified native
exports from the approved assemblies, with nearest-neighbour 2× and 3× copies.
Use the earlier interaction previews only for behaviour.

To refresh exports after an approved delivery, fetch `origin visual-reviews`
in a trusted checkout and run `.venv/bin/python -I factory/references/export.py`.
Review the seven PNGs and their manifest together. Jobs never run the gallery
or need the review branch.

Game captures stay in `frames/`. Compare those with the corresponding
reference PNGs. Reference images never count against the 21-scenario or
24-snapshot limits. If the archive cannot render, the job stops before starting
a worker. Check Chromium and the archive with
`.venv/bin/python -m unittest discover -s factory/tests -p test_ui_refs.py`.

Scenarios default to the pumping station. Add `"route": "caelbridge"` to
the top-level JSON object to start at Central Station. Only `pump` and
`caelbridge` are allowed. The host sets this for one guest at a time.
The 21 files share the same 15-minute budget. Preserve the 18 existing
pump scenarios when adding the three live menu scales.

The coder's `checks.sh --worker` validates scenario counts and flags new
snapshots with unchanged criteria. Reusing an existing scenario is fine.
Include each additional criterion it demonstrates and cite only the snapshots
that actually exist at each resolution. The independent capture and verification
steps still decide whether the evidence is sufficient.

## Planning a hunting ground

Use the [owner planning workflow](../docs/art/plans/README.md) for asset discovery,
parallel refinement, one production decision and dependency-based dispatch.

## Running a compositor card

Run `factory/bin/board setup` after updating the PM checkout to register
`implementer:compositor`. Give the scene card only that implementer label.
Codex assembles one [scene definition](../docs/art/scenes/README.md), then
fresh Codex sessions review fidelity and verify the measurements. The owner
still directs the art and approves the assembled scene for integration.

In the issue body include the following plain lines. Replace the example
values and repeat the input line for every distinct approved PNG.

```text
Scene: meridian-gateway
Visual target: meridian-sunset-v2
Scene input: docs/art/scenes/meridian-gateway/sunset.png
Scene input: docs/art/studies/meridian-skyline/skyline.png
```

Specify the canvas, anchors, camera stops, motion, intended depth and HUD
clearance. Use GitHub dependencies for all unfinished input cards. Wait for
asset approval, the registered target and all inputs on main before Ready.
The launcher checks the inventory and imports only
`docs/art/scenes/<slug>/scene.json` on DONE. Missing or unsuitable artwork
goes back to its artist. A blocked compositor publishes no partial layout.

The compositor validates the HTML and lists visual checks for review.
Only the gate launches Chromium. See the [decision record](../docs/architecture/scene-capture.md).
The gallery saves native PNGs in
`factory/jobs/<issue>/round-<n>/frames/gallery.out/` with an ordered
`scene-<slug>-motion.md` index. Its first line identifies the layout by
SHA-256. Remaining lines give each PNG digest and filename. The launcher
checks the index against capture.md, the layout and every frame before
supplying the same evidence to both reviewers.

The [inspection decision](../docs/architecture/compositor-review.md) describes
bounded calls and qualification. Before commissioning an animated or
multi-view ground, add its trusted profile to tools/art/scene_motion.py.
Specify a tested HUD fixture or explicit none, map-specific anchors and
camera stops. A new overlay requires its own parity test against the game.
Never reuse the expedition fixture on another map.

Compositor review and verification each use a fresh Terra medium session
per packet. Cite the required scene frame prefix for every assigned sheet.
A sheet filename cannot establish frame identity. Malformed INSPECTED rows
get a targeted retry before subdivision. See the [round 6 findings and
qualification](../docs/architecture/compositor-review.md#round-6-protocol-correction--17-december-2026).

Each role consumes native packet attachments in order. Progress lives in
round-<n>/inspection/<role>/<identity>/ with the budget, delivery hashes,
call records and accepted observations. Keep those files with the round.
Only the coordinator writes progress. A provider resume rechecks the gate
and evidence, and continues completed packet work under the same identity.
A technical stop identifies the failing packet or budget. A single still
without a ground profile uses direct review.

Art and compositor workers stage disposable copies in the job's worker
outbox. Each packet has its own sandbox. Only validated reports and inspection
checkpoints survive normal cleanup. Before launching a role, the coordinator
checks the job volume for 512 MiB for compositor review or verification and
256 MiB otherwise. Where supported it also tests the account's allocation.
This is a preflight, not a reservation. On a storage hold check both free
space and the account quota on the jobs volume. Preserve the captures and
inspection records. No job should be resumed automatically.

For an owner-authorised recovery of a stopped compositor review or
verification, use the exact PM feedback `retry compositor review only`.
This requires a prior DONE and successful gate and capture. The coordinator
retains the old round, records the previous loop state and carries the
implementation handoff into a new round. It checks the same head and patch,
recaptures and compares the motion digest. Drift or failure stops recovery.
There is no implementation fallback. Normal publication is possible only
after both roles pass. Use separate offline fixtures for qualification.

Inspect the images in order at native scale. Compare stop loops and both
pan directions, including the turnaround and return. Check the raw frames
for seams, depth and occlusion. Inspect details with a crop that follows
the layer. Compare the expedition strip and wounded monster overlay with
the raw frames at the camera Y in the brief. For example, from a review
workspace with the trusted Python interpreter and tools directory set:

```sh
index=captures/scene-glasswater-station-motion.md
"$python" "$tools/inspect_scene.py" "$index" .tmp/pipe --x 304 --hud-y 62 --crop 360 105 100 96
for phase in out back; do
  "$python" "$tools/inspect_scene.py" "$index" ".tmp/$phase" --phase "$phase" --crop 864 90 64 48 --follow 50
done
```

The helper prints the source PNG for each cell in row order. Cite the
first and last filename of every stop and pan leg under `## Motion evidence`
in both reports. Describe what was visible, including loop wraps and
clearance. Missing evidence prevents PASS. Game timing, live patrols and
controller feel still need integration and playtesting.

After merge, inspect the offline scene with `arcane_art` from a synced checkout.
For new hunting grounds record the owner's pan and motion review on the
[tracking epic](../docs/production/README.md). Withhold integration filing
until approval. Keep existing human review issues and their dependencies intact.

## Running an artist card

Use a signed-in Codex CLI on the PM host (tested on Linux with 0.177.1).
Run `codex login status` as the PM user. Set up the main checkout's art
dependencies as in AGENTS.md. Models and effort are in `factory/config.json`.

Give an approved implementation card exactly one implementer label,
`implementer:artist`. Describe the deliverable, its path and measurable acceptance
criteria. The owner moves the card to Ready. The running PM uses the same
queue, retries, checks, capture, PR and merge steps as for a coder.

For new style and scene studies, follow the [concept approval workflow](../docs/art/targets/README.md).
A plain `Visual target: slug` line selects one approved PNG on the PM host.
The launcher checks the digest and attaches a fresh disposable copy to each
Codex art role. Unapproved, missing or changed selections stop before execution.
The review report must include the target filename and observations under
`## Visual comparison`. The launcher checks for that evidence, while the
reviewer judges artistic quality. Cards without a selection keep their existing
workflow. External links alone cannot deliver images to offline workers.

For full-game interface artwork, link the relevant [UI study](../docs/ui/README.md)
using a path containing `docs/ui/`. That path, the phrase `UI art` or a reference
to #114 in the issue selects the offline UI references for all three art roles.
The launcher copies the guides, tracked preview source and PNGs from the card
checkout. Compare against the HUD still and character backdrop. The archived
HUD capture is 640×361. Use the 640×360 canvas for layout measurements.
Read the HTML as layout data only. The sandbox does not run the gallery.
These copies are disposable and separate from any explicit visual target.
Use a study under `docs/art/studies/` for UI components.

1. Codex draws in a scratch copy. On DONE, and on BLOCKED, the launcher commits only
   `asset.json`, `sprite.lua` and `render.png` under `assets/{sprites,gear}/<name>/`,
   or Lua, PNG and README.md files under `docs/art/studies/<name>/`. It drops any
   other new file and lists it in the report. A change to any other existing file,
   or a deletion, blocks the round. After BLOCKED the files are unreviewed work: the
   card still goes to Needs human, and the next round continues from them.
2. After the gate, capture plays every changed study and asset in the offline
   gallery (`tools/art/gallery_check.py`) in headless Chromium, under the gate's
   sandbox profile with its temp folder in the judge folder. Each clip must show
   the submitted pixels at 1× for each frame's Lua duration. The results go to
   `capture.md` and screenshots to `frames/gallery.out/`. This needs Playwright's
   Chromium on the PM host.
3. After checks and capture pass, a separate Codex art reviewer inspects the
   actual images against the brief, style guide and golden references.
4. On PASS a fresh Codex technical verifier checks the submitted images, the
   gate’s two seeded renders and the gallery playback lines. CHANGES or FAIL goes back to the artist.
   The owner and Art Director resolve art lock decisions outside this loop.

Codex tools have no network or Git access to the checkout. The launcher
uses the installed CLI login and a restricted permissions profile. Only the
workspace is writable, so `TMPDIR` points at its `.tmp` folder. Chromium can't
run under Codex's network-off seccomp filter, which is why capture, not a Codex
role, plays the gallery. Review
and verification workspaces are discarded. See the ArtistLoop view in
[Structurizr](../docs/architecture/workspace.dsl). Keep game integration on a
separate coder card with an issue dependency on the artist card.

### Codex usage and recovery

The drawing worker uses Astra at medium effort. Terra reviews the visuals at
medium effort. Luna verifies acceptance criteria at low effort. The latter two
receive file names and image dimensions. They can inspect changes.diff on
demand. A passing gate already compares two renders and the submitted PNG.

Each artist invocation appends a row to the card's `runs.jsonl`. For
[direct studies](../docs/art/studies/README.md), `bin/artist-study` prints
the same row with the worktree name and appends it to the local, gitignored
`factory/study-runs.jsonl`. Full logs stay in a private temporary directory.

- Compare `model`, `effort`, `seconds`, `verdict` and `exit_code` across similar briefs.
- `usage` includes reported input, cached input, output and reasoning tokens.
  Uncached input equals input minus cached input when both are available.
  Reasoning is included in output. Missing usage is unknown, especially after
  interruptions. These counters cannot measure subscription percentage.
- `render_iterations` counts visible `rendered` lines from completed Codex
  commands invoking `art.py study` or `art.py render`. This is an estimate.
  Hidden output and custom scripts can hide renders. Repeated renders count
  even if the image is unchanged. This field is for comparison only.

A Codex usage limit pauses artist work like any other provider's limit: see
[Usage and rate limits](#usage-and-rate-limits). If drawing was interrupted
before DONE, the scratch copy is discarded and that step starts over.

For a card already in Needs human with “artist-review gave no verdict”, give
the PM the feedback `retry review` to recheck the existing work and restart
review. Feedback requesting a change still goes to the artist.

## Usage and rate limits

A worker that stops because its provider is out of capacity hasn't failed, and
its card doesn't go to Needs human. `factory/lib/factorykit/capacity.py` reads
why it stopped from the CLI's own result fields (Claude's `api_error_status`,
`api_error_type`, `api_error` and `result`; Codex's `turn.failed` and `error`
events), never from the model's words. For Claude:

| What stopped it | Kind | Waits until |
|---|---|---|
| `usage_limit_reached`, or "You've hit your … limit" | usage | the reset it names, plus 2 minutes; else 30 minutes, doubling to 2 hours |
| 429, `rate_limit_error`, or "Too Many Requests" | rate | the reset it names, plus 2 minutes; else 5 minutes, doubling to 1 hour |
| 529, `overloaded_error`, a 5xx, a 408, or a timeout or connection error | unavailable | as rate |
| 400, 401, 403, 404, 413, or an authentication, permission or billing error | none | goes to Needs human at once, with the API's message |
| any other API error | none | the step's usual second try, then "gave no verdict" |

Codex's error events carry only a message. "hit your usage limit" is a usage
limit; 429, "Too Many Requests" or "rate limit" is a rate limit; "overloaded",
"service unavailable", "internal server error", a gateway timeout or a status
5xx is unavailable. Any other Codex error gets the step's usual second try, then
"gave no verdict".

A reset such as `resets 8:10pm (Europe/Copenhagen)` is read in the zone it
names, and a clock without a zone in the host's. A clock already past is
tomorrow's, so a reset at 1am read at 11pm waits overnight. A weekly limit's
`resets Dec 18, 5pm`, Codex's `try again at Dec 19th, 2026 3:14 PM`, or
`resets Thursday 9am` waits for that day. A message
whose reset can't be read, such as one with an unknown zone or one more than 8
days ahead, gets the backoff.

When a worker hits a limit:

1. The loop records a pause for that provider (`claude` or `codex`) in
   `factory/jobs/capacity.json`, under a lock. Workers of several cards that
   hit the same limit join one pause, with every card listed in it.
2. The run stops with `WAITING: Claude usage limit until 2026-12-14 20:12 CET`.
   The card stays In progress. `loop.json` keeps its attempt unfinished and
   records the wait under `waiting`. The worktree, the branch, the round's
   files and the owner's feedback stay as they are.
3. `board queue` turns `start`, `resume` and `feedback` into `hold` for every
   card whose implementer, reviewer or verifier uses the paused provider. A card
   whose roles all use another provider goes on. A worker that would start
   during the pause stops before it runs.
4. When the pause ends, the coordinator sees `resume`
   and runs `run implement <n> --resume`. The step that hit the
   limit runs again, in the same round. Steps that already gave a verdict aren't
   rerun, unless the gate's head changed. A reviewer or verifier that changed
   the branch before its limit fails the round with CHANGES or FAIL, as it
   would after a verdict, so its change can't pass through the wait.

A wait spends nothing. The interrupted step gets both of its tries again, and
the round still counts as one of `max_rounds`. A worker that gives a verdict
ends its provider's ended pause and resets its backoff. The pause survives a
restart of the PM or the machine, because it lives in files. `run.lock` lets
only one loop run a card. A resume that comes before the pause ends returns
`WAITING` again without running the gate or any worker.

Where to see it:

- `board summary` starts with one line per pause, with the reason, the cards,
  the reset time and the time left. Each waiting card's line ends with its own
  wait.
- `board queue` shows `hold` with the pause's end. The note never shows the time
  left, so the queue changes only when the pause starts or ends.
- The dashboard shows a banner per pause, with the time left.
- GitHub gets nothing. Waiting moves no card, writes no comment and changes no
  label.

Waiting only delays work. Every gate, review and verification still runs on
the resumed work, and nothing is approved for it.

The Python coordinator keeps running while Claude is paused. It can still
process independent Codex cards and report status. Restart it with
`make factory up` if you stopped it.

### Reproducing a storyboard

Each study PNG has a Lua source with the same base name. For example, from
the main checkout, render a study and check all art with these commands.

```sh
.venv/bin/python tools/art/art.py study docs/art/studies/sweep/impact.lua
.venv/bin/python tools/art/art.py lint
```

Return a Pixelaite sprite from each source. Frames are composited in layer
creation order and laid out left to right at native scale. Keep timing notes
in README.md. Full lint renders each study twice with different random seeds
and compares RGBA pixels and dimensions against the committed PNG. It fails
on missing sources, missing images, divergent renders and stale images.
The same comparison covers pixel concepts with sprite.lua and render.png
under assets/concept. Watercolour paint.js sheets and auxiliary previews
stay separate. Asset-specific lint still checks only the requested assets.
Use the palette and skeleton modules from assets. Drawing scripts should
never use the clock, file I/O or environment variables.

## How the agents interact

The agents never talk to each other directly. The owner approves work on the project
board, the PM starts scripts, and the scripts start each worker and pass its result
along.

### Who talks to whom

Arrow labels read "what goes out / what comes back". Dashed parts aren't built yet.

```mermaid
flowchart TB
    owner(["Owner (you)"])

    subgraph sessions["Your own sessions"]
        directors["Game director<br/>Art director"]
        filecard["File card skill"]
        directors -->|"approved idea"| filecard
    end

    board[("Project board")]
    pm{{"Python coordinator"}}

    subgraph scripts["Factory scripts"]
        boardcmd["board"]
        loop["run implement"]
        devops["run devops"]
    end

    subgraph workers["Sandboxed workers"]
        implementer{{"Implementer<br/>Claude coder or Codex artist/compositor"}}
        reviewer{{"Reviewer"}}
        verifier{{"Verifier"}}
        devopsworker{{"DevOps worker<br/>planned"}}
    end

    github[("GitHub PR and main")]

    owner <-->|"makes decisions with"| directors
    filecard -->|"adds card to Backlog"| board
    owner ==>|"moves card to Ready"| board
    owner <-->|"feedback, Needs human"| pm
    pm <-->|"queue, move"| boardcmd
    boardcmd <-->|"checks and moves cards"| board
    pm <-->|"start / READY or stuck"| loop
    pm <-->|"start / MERGED or RECHECK"| devops
    loop <-->|"① issue / DONE or BLOCKED"| implementer
    loop <-->|"② diff / PASS or CHANGES"| reviewer
    loop <-->|"③ build / PASS or FAIL"| verifier
    devops -.->|"conflict or failed checks"| devopsworker
    loop -->|"opens PR"| github
    devops -->|"merges checked head"| github

    classDef planned stroke-dasharray:5 5
    class devopsworker planned
```

### What happens to one card

A card gets three rounds. If it still fails, it goes to **Needs human**.

```mermaid
flowchart LR
    ready(["Card in Ready"]) --> implement{{"Implementer<br/>builds and commits"}}
    implement -->|"DONE"| gate["Gate and capture<br/>(scripts)"]
    gate -->|"PASS"| review{{"Reviewer<br/>reads the diff"}}
    review -->|"PASS"| verify{{"Verifier<br/>tests each criterion"}}
    verify -->|"PASS"| pr["Script opens PR"]
    pr --> merge["DevOps pass<br/>syncs, gates, merges"]
    merge -->|"MERGED"| done(["Done"])

    gate -->|"FAIL"| implement
    review -->|"CHANGES"| implement
    verify -->|"FAIL"| implement
    merge -->|"RECHECK"| gate

    implement -.->|"BLOCKED"| human(["Needs human (you)"])
    review -.-> human
    verify -.-> human
    merge -.-> human
    human -.->|"your feedback"| implement
```
