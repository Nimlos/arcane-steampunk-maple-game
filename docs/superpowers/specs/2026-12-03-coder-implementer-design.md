# The coder implementer and headless game verification

Status: draft for the owner's approval. Date: 2026-12-03.

This is step 3 of the factory roles design
(`docs/superpowers/specs/2026-11-27-factory-roles-design.md`). Read that design first:
this one only adds to it.

## Intent

The owner is close to building the first playtest: a gray-box expedition at a frontier
pumping station that tests how movement feels on a gamepad. The factory should write
that code. Step 2 built the board, the loop, the gate, and the PM, and its live check
passed on 2026-12-03, but no implementer exists: `factory/skills/` holds only `pm`, so
`factory/bin/run implement` has nothing to start.

Step 3 gives the factory its first implementer, the coder, with its reviewer and
verifier. It closes the safety gaps step 2's final review deferred to "before the first
Ready card". It proves the whole path on the first playtest card, then deletes the
legacy `/factory` pipeline.

The owner chose the first playtest card as the proving card, over a pure-logic card,
because the playtest is the reason for the work. So the verifier must be able to check
a running game, not only unit tests.

## What the probe found

On 2026-12-03 a real worker ran under `factory/runtime/claude-worker.json` and tried
the `run-ebitengine-app-headless` driver on `spikes/01-layered-character/game`. Outside
the sandbox the same command captured a 640x360 frame in 5.5 seconds.

1. The shared Go build cache (`~/Library/Caches/go-build`) isn't writable. A cache
   inside a writable folder fixes it.
2. Binding the Unix socket between host and guest is denied.
3. With sockets allowed in a probe copy of the settings, the hidden host window's
   event loop never received a frame from the window server and waited 10 minutes.
   The sandbox denies the GPU and window-server connection.

Opening (3) would give branch-written code access to the owner's desktop session. The
owner kept the trust boundary and chose approach A below.

## Goals

- `factory/skills/coder/` with `SKILL.md`, `review/SKILL.md`, and `verify/SKILL.md`,
  run by the existing loop.
- The verifier checks game behavior with no GPU in its sandbox: logic through the
  game's simulation, visuals through frames a trusted factory script captures.
- The four deferred safety fixes from step 2, done before any real card moves to Ready.
- The first playtest card filed, moved to Ready by the owner, and carried to Done by
  the factory without help.
- After that run, the legacy pipeline is deleted.

## Non-goals

- The artist implementer (step 4) and DevOps workers and releases (step 5).
- CI. No `.github/workflows/` exists; DevOps passes don't wait on CI yet.
- A Linux container capture backend. It is the likely upgrade (software rendering in a
  container is a stronger boundary than the macOS sandbox), but not now.
- A separate PO skill. See Decisions.
- Codex workers. They stay disabled.
- Golden-image regression tests. Captured frames are evidence for one round, not
  committed goldens.

## Anti-goals

- **Branch code with the owner's desktop or credentials.** No worker and no
  worker-written code runs with GPU, window-server, network beyond the Go module proxy,
  or GitHub credentials.
- **A verifier that rubber-stamps.** A verifier that passes a criterion it never
  exercised is worse than none. Every PASS names the evidence per criterion.
- **Workers editing their own judgment.** No worker can write the gate result, the
  frames, `evidence.json`, `loop.json`, or another step's verdict.
- **Capture that judges with the branch's own tools.** The host driver comes from the
  main checkout, like `checks.sh`, so a branch can't change how it is judged.

## Constraints

- Everything in the factory roles design still holds: the board, Ready as the trust
  boundary, `forbidden_paths`, no owner review before merge, workers commit but never
  push.
- `factory/`, `.claude/`, `.agents/`, `.github/`, and `AGENTS.md` are forbidden paths:
  the coder can't change the capture driver, its own skills, or CI workflows.
- macOS, Apple silicon. `sandbox-exec` is available; Anthropic's `srt` is not installed.
- Ebitengine v2.10.6 has `exp/vmhost`. Host and guest must use the same Ebitengine
  version.
- Game rule, from the gamelint design and the vision's multiplayer proposal: game logic
  packages never import Ebitengine. Logic runs in integer ticks at 60 per second.

## Approaches

How the verifier checks a running game:

1. **Simulation in the sandbox, frames from a trusted script. Chosen.** The verifier
   checks logic criteria by driving the game's simulation with Go code in its sandbox.
   For visual criteria, the implementer commits input scenarios; after the gate, a
   factory script runs them with a trusted host outside the sandbox and the branch's
   game sandboxed, and saves the frames for the verifier.
2. **Simulation only.** The same without frames. Smaller, but nothing checks that the
   game shows anything until a later step.
3. **Widen the verifier's sandbox** for GPU, window server, and sockets. Least code;
   breaks the trust boundary.

The owner also asked whether Godot would help. Godot's `--headless` runs the whole game
without a GPU, but draws nothing, so frames hit the same wall. Switching would discard
the Go plan, the gamelint design, and the Ebitengine skills. The owner stayed with
Ebitengine.

## Design

### The game contract the coder follows

The first card creates the game module. From then on:

- A Go module at the repo root, `cmd/game` as the entry point, Ebitengine v2.10.6.
- Logic in packages under `internal/` that never import Ebitengine. Input reaches the
  logic as a plain per-tick command struct; rendering reads logic state and never feeds
  back.
- Every visual criterion has a scenario (below).

The coder skill states these rules and the reviewer checks them. They live in the
skill, not in config, because they are this game's rules.

### Scenarios

A scenario is a JSON file the implementer commits under `scenarios/`, one per visual
acceptance criterion or more. It lists steps in order:

```json
{
  "card": 21,
  "criterion": "Tap and hold give the same jump arc",
  "screen": [640, 360],
  "steps": [
    {"advance": 30},
    {"press": "gamepad:A"},
    {"advance": 1},
    {"release": "gamepad:A"},
    {"advance": 20},
    {"snapshot": "tap-peak"}
  ]
}
```

Steps: `advance` ticks, `press` and `release` a key or gamepad button, `stick` sets an
axis, `snapshot` saves the current frame under a name. Scenarios stay in the repo: they
are the game's growing set of runnable examples.

### Capture

`factory/bin/capture <worktree> <out-dir>` runs every `scenarios/*.json` in the
worktree and writes `<out-dir>/<scenario>/<snapshot>.png` plus `capture.md`, whose first
line is `CAPTURE: PASS` or `CAPTURE: FAIL`.

- **Host:** a Go program in `factory/capture/`, adapted from the skill's `_driver`. It
  is built and run from the main checkout, outside any sandbox, with a hidden window,
  an allow-listed environment, and its own temporary HOME and TMPDIR. It reads a
  scenario, steps the guest, injects input, and saves snapshots. It is factory code, so
  a branch can't change it.
- **Guest:** the branch's `cmd/game`, built with `-tags ebitenginevmguest` under a build
  profile that writes only the judge's build cache, temp folders, and output binary. It
  runs under `sandbox-exec` with a profile that denies network, denies reading the gh
  config folders and Keychains, allows writes only to its HOME and TMPDIR in the round's
  judge folder (see The Go cache), and allows the one Unix socket the host listens on.
  Its environment is exactly the allow-list the host is given, plus the endpoint.
- **Version check:** capture fails with a clear line when the worktree's Ebitengine
  version differs from the host's.
- Each scenario gets a tick limit and a wall-clock timeout. A guest that crashes or
  stops responding fails that scenario, with its log in `capture.md`.
- Caps: at most 16 scenarios, 16 snapshots per scenario, and 15 minutes for all of a
  capture's scenarios together. Each build, like `checks.sh`, gets
  `checks_timeout_minutes` (20 by default). A scenario beyond a cap fails with a line
  that says so. Every build and host runs in its own process group, killed when it ends.
- No `scenarios/` folder: capture writes `CAPTURE: PASS` with "no scenarios" and the
  loop goes on.

### The loop

After a passing gate, `run implement` runs capture into `round-<N>/frames/`. A failing
capture fails the round like a failing gate: the implementer gets `capture.md` and no
reviewer runs. The board's Step stays Implementing during the gate and capture.

`evidence.json` gains the `capture.md` path. The verifier reads the frames; the
reviewer doesn't.

### The three skills

All three adapt the legacy agents to the loop's interface in `workers.py`: the prompt is
the skill text, the card header, the input files as quoted data, and the result file
whose first line carries the verdict.

- **Coder (`SKILL.md`), Sonnet.** Adapted from `.claude/agents/builder.md`. Reads
  `AGENTS.md`, the issue snapshot, and any failing gate, capture, review, or verify file
  it is given. Builds, writes unit and simulation tests, writes scenarios for visual
  criteria, runs the main checkout's `checks.sh` with the worker cache, commits with
  explicit paths, leaves the tree clean, and writes `implement.md`: `DONE` or
  `BLOCKED: <why>`. Never pushes, never opens a PR, never touches forbidden paths.
- **Reviewer (`review/SKILL.md`), Sonnet.** Folds the legacy code, UI, UX, and security
  lenses into one checklist, applying the UI, UX, and security sections only when the
  diff touches those surfaces, plus the game contract above. Carries the `approver`'s
  escalation rules (Open or Proposal items in `docs/vision.md`, new dependencies,
  shared art contracts, third-party code, and so on): when one applies, it writes
  `NEEDS-HUMAN: <rule>` instead of PASS, unless the card approved that exact decision
  (see Decisions a card approves). Writes `PASS`, `CHANGES`, or `NEEDS-HUMAN`.
- **Verifier (`verify/SKILL.md`), Haiku.** Reads the gate result, then checks each
  acceptance criterion: logic criteria by writing and running throwaway Go in the
  worktree that drives the simulation (deleted before it finishes, so the tree stays
  clean), visual criteria by viewing the captured frames. A criterion with no evidence
  is a FAIL, including a visual one with no scenario. Writes `PASS` or `FAIL` with one
  evidence line per criterion, or `NEEDS-HUMAN` when a criterion can't be checked by
  either route.

### Decisions a card approves

The owner's Ready move approves the decisions a card names. Without this, the first
card always stops in Needs human: it adds Ebitengine as a dependency, and it settles two
Proposals in `docs/vision.md` (logic kept apart from rendering, from the multiplayer
proposal, and gamepad-first input, from the platform proposal).

- **`file-card`** gains a section, `## Decisions this card makes`, written when the card
  adds a dependency or settles an Open or Proposal item. One bullet per decision, naming
  the dependency and version, or quoting the `docs/vision.md` line it settles. The
  owner sees the list before moving the card to Ready. A card with no such decisions
  leaves the section out.
- **The reviewer** reads that section from the issue snapshot taken at the Ready move,
  so an edit to the issue after Ready approves nothing. It passes a change that matches
  a listed decision and still escalates anything the list doesn't name, including a
  different version of a listed dependency.
- **`docs/vision.md`** doesn't change in the factory. The owner records the settled
  Proposals as Decided in their next `/game-direction` session. When the PM moves a
  card with listed decisions to Done, it tells the owner which ones to record.

### The deferred safety fixes

From step 2's final review (ledger `.superpowers/sdd/2026-11-27-factory-board/`):

1. **Sandbox the gate's `checks.sh`** with the same `sandbox-exec` profile family as
   the capture guest: no network except the Go module proxy, no credentials, writes
   only to the worktree, the card's judge cache, and the gate's output.
2. **Workers can't write trust state.** Today `--add-dir <card folder>` lets a worker
   write anything there. Each worker instead gets a private output folder; the script
   copies its one result file into `round-<N>/` after it exits. On resume, rerun the
   gate and capture instead of trusting files on disk.
3. **Probe `.git` writes.** Check whether a worker can write `.git/config`,
   `.git/hooks/`, or `.git/worktrees/*/config` of the main repo. If it can, deny those
   paths in the worker settings, or have the scripts refuse to push when any of them
   changed during the round.
4. **Recheck Merging before merging.** `run devops` checks that the card is still in
   Merging right before `gh pr merge`, not only at the start.

Also from that review: add `.github/` to `forbidden_paths` in `config.json`, so the
factory can't add or change CI workflows. The owner decided this.

### The Go cache

Each card gets two Go build caches, outside the trust files:

- **The worker cache**, which workers write.
- **The judge cache**, which only the gate and capture write. Workers can't read or
  write it.

Go caches compiled packages and `go test` results by hashes of their inputs. A worker
that could write the gate's cache could plant a cached "ok" result or a compiled package
that doesn't match the source, and the gate would pass it. So the gate and capture never
share a cache with workers.

Branch code runs inside the judge's own sandbox too, so the judge cache doesn't persist.
Each judging run gets a fresh folder: round N's gate and capture share
`judge/round-<N>`, and a DevOps gate gets `judge/devops-<k>`. Starting one removes every
older judge folder, so nothing branch code wrote into a build cache reaches a later
round, and disk use stays bounded. Each round builds Ebitengine from scratch, which the
owner accepted. Inside a round, branch code can't write the module cache (`judge/mod`):
Go doesn't re-hash cached modules, so an edited module source would be trusted.

Module downloads go through `proxy.golang.org`, which the worker sandbox already allows.
The trusted process downloads before each sandboxed run, under a download profile:
network allowed, credentials denied, and writes only inside the target cache. The
profile matches real paths, so a symlink planted in a worker-writable cache can't lead
a write out of it.

### The first card

Drafted in the owner's session with the `file-card` skill, shown to the owner, filed
with `implementer:coder`, and moved to Ready by the owner. Proposed content:

- Go module at the repo root, `cmd/game`, Ebitengine v2.10.6.
- A 640x360 game screen scaled by whole numbers, with a gray-box player on flat ground.
- Walk with the stick or arrow keys; jump with gamepad A or Space.
- Logic in a package that doesn't import Ebitengine.
- Acceptance criteria from `docs/design/movement-and-world-navigation.md`: from the same
  spot, a tapped jump and a held jump reach the same peak and spend the same ticks
  airborne (simulation); a frame shows the player on the ground at 640x360 and a frame
  at the jump's peak (scenario).
- Decisions this card makes: add Ebitengine v2.10.6; game logic never imports
  Ebitengine and reads input as a per-tick command (multiplayer proposal); gamepad
  first, with keyboard as a fallback (platform proposal).
- Out of scope: exits, monsters, combat, the minimap, art.

### Proving run and legacy removal

The PM (`factory/bin/pm`, `/pm run`) carries the first card from Ready to Done. If the
loop ends in Needs human, the owner and the builder fix the cause and rerun. When the
card reaches Done, delete `factory/bin/job`, `factory/bin/route`,
`factory/dashboard.html`, `.claude/agents/`, `.claude/skills/factory/`, the legacy
`factory` labels, and the legacy keys in `config.json` that only those used, and update
`AGENTS.md`, the skills README, and `docs/architecture/workspace.dsl`.

## Decisions

From the owner:

- The first playtest card is the proving card.
- Approach A: simulation in the sandbox, frames from a trusted capture script.
- Stay with Go and Ebitengine.
- A card's Ready move approves the decisions it lists under `## Decisions this card
  makes`; the reviewer escalates anything else.
- `.github/` is a forbidden path.

Calls made in this design, open to change:

- No separate PO skill in step 3. `file-card`, used from `/game-direction`,
  `/art-direction`, or the owner's session, already files single-implementer cards with
  acceptance criteria to Backlog, which is the PO's job in the roles design.
- Scenarios are committed JSON under `scenarios/`, written by the implementer.
- `sandbox-exec` for the gate and the capture guest, because `srt` isn't installed and
  `sandbox-exec` ships with macOS.
- Capture runs inside the gate step, so a capture failure is a gate-like failure.
- Separate Go caches for workers and for the gate and capture, so a worker can't plant
  cached test results or compiled packages that the gate trusts.
- The reviewer reads approved decisions from the Ready-time issue snapshot, and the
  PM reminds the owner at Done to record settled Proposals in `docs/vision.md`.
- Model tiers stay as `config.json` sets them: coder and reviewer Sonnet, verifier
  Haiku.

## Known residuals

- Workers can write other `refs/heads/*` and the shared object store
  (`<common>/objects`), and git doesn't re-hash loose objects. Publish pushes only the
  gated sha, and DevOps merges only the verified head, so nothing unreviewed reaches
  main. A later step can give workers a private object directory that reads the main
  store as an alternate.
- The gate and capture judge the working tree, including files ignored by a committed
  `.gitignore`.
- A guest that calls `setsid` escapes the process-group kill. It stays sandboxed.
- Workers can't add Go modules beyond the seeded set (Ebitengine v2.10.6 and its
  dependencies), because `proxy.golang.org` redirects zips to
  `storage.googleapis.com`. Allowing that domain is the owner's call.

## Left to the builder

- The exact `sandbox-exec` profiles, within the rules above.
- The scenario schema's details: key and button names, stick values, validation.
- How the host reports guest logs and timeouts.
- How the private worker output folder is wired into `workers.py` and the settings.
- Tests in the style of `factory/tests/`, including a capture test against a tiny guest
  fixture.
