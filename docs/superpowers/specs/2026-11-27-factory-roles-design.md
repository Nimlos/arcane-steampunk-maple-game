# Factory roles: PO, PM, implementers, and DevOps on the project board

Status: approved by the owner on 2026-11-27, then amended the same day: no owner
review before merging (see When the owner is involved).

## Intent

The owner works alone, with agents standing in for a studio team. Today's factory
is a fixed pipeline (intake → spec → build → gate → review → approve) that runs
only on Claude, keeps its state in `factory/jobs/*/job.json`, and starts from
issues labeled `factory`.

The owner and a colleague worked out a different shape: a small studio of roles,
each one a skill, each one free to run on the model that suits it. High-level
thinking (product, art direction, game direction) can run on ChatGPT models, and
hands-on work (code) on Claude models. In the long run every role is a skill on a
model-agnostic framework. This design is the first step there.

The framework stays in `factory/` for now. It may move to its own repo later, so
game-specific parts (checks, disciplines, path rules) live in config, not in the
role skills.

## Goals

- Six role types with clear boundaries: PO, PM, implementer, reviewer, verifier,
  and DevOps, plus the art director and game director at the PO's level.
- The project board is the single source of truth for where every piece of work
  stands.
- Each role and subskill runs on the runtime, model tier, and effort that config
  names for it, Claude or Codex, so vendors can be mixed per role.
- Each implementer has its own implement → review → verify loop, which the PM
  doesn't drive.
- The owner approves every piece of work before the factory builds it, and a
  script, not an instruction, enforces that.

## Non-goals

- Implementers other than the coder and the artist. The level designer, sound
  engineer, and others come later, on the same pattern.
- The game director skill. It is a high-level role at the PO's level, but it gets
  its own design session (it was already the next project after the art lock).
- A PM that runs in Codex. The PM skill is written runtime-neutral, but only
  Claude Code runs it in this design.
- Direct model-to-model messaging across vendors. Roles hand off through files and
  the board until a better cross-model channel exists.
- Deploys. The factory merges and tags; it never ships builds.
- Defending against a hostile user on the owner's machine. The trust rules below
  guard against model mistakes and against text in issues and code steering a
  model.

## Anti-goals

These would make the project a failure even if it technically works:

- The factory builds something the owner never approved, or builds a different
  version of an issue than the one the owner approved.
- A card reaches a stage it hasn't earned, for example Merging without a passing
  verification. Every move needs evidence a script checks.
- The factory merges code that differs from what was reviewed and verified.
- Changing which model runs a role means editing role skills instead of config.

## Constraints

- **Nested agents.** In Claude Code, a subagent can't start subagents, so no role
  runs as a Claude Code subagent. Every worker is its own top-level process.
- **GitHub login today.** In this repo's shell, `gh` acts as the owner's work
  account because `GITHUB_TOKEN` leaks in from the environment. Every factory
  script unsets `GITHUB_TOKEN` and sets `GH_CONFIG_DIR` explicitly.
- **Codex CLI.** The machine has `ChatGPT.app` but no `codex` command. Codex
  workers need the CLI installed (an owner setup step).
- **The art lock** (`docs/art/style-guide.md`, `assets/palette.lua`,
  `assets/skeleton.lua`, `assets/kinds.json`, `assets/golden/`, `assets/concept/`)
  changes only through the art director, with the owner. Factory work never
  changes it.
- **`factory/checks.sh`** stays the deterministic check suite. No model judges
  whether checks pass.
- **No legacy work in flight.** No open issue carries the `factory` label and
  `factory/jobs/` is empty (checked 2026-11-27).

## Approaches

### How the roles run

1. **Two listener sessions, one in Claude Code and one in Codex**, each claiming
   cards for its roles and spawning subagents natively. Rejected: cross-vendor
   loops (a Claude coder with a Codex reviewer) have to go through the board, the
   two sessions need locking, and sessions spend tokens while the board is idle.
2. **A model-free dispatcher script** that polls the board and starts every role,
   the PM included, as a headless process. The most model-agnostic option. Not
   chosen yet: the owner wants to talk to the PM.
3. **One interactive PM session with headless workers. Chosen.** The owner keeps a
   PM chat open and can talk to it, like `/factory` today. The PM starts work as
   background script runs, and the scripts start each worker as a headless
   `claude -p` or `codex exec` process. The owner picked this "for now, until we
   find a better solution for cross-model communication".

### Where state lives

Today `factory/bin/job` keeps state in `job.json` and a dashboard renders it. The
owner chose the existing GitHub project board instead: it is visible, it already
holds work, and GitHub records who moved each card.

### What the board shows during the implementer loop

1. **Card stays in In progress; a Step field shows the loop. Chosen.** The PM
   keeps sole ownership of Status, the loop stays out of the PM's hands, and the
   owner still sees progress.
2. **The PM moves the card In progress ↔ In review for each loop step.** Rejected:
   the PM would drive the loop.

### Whose GitHub identity the factory uses

1. **A separate GitHub account for the factory. Chosen.** The owner stays Nimlos;
   the factory acts as its own account, so scripts can tell the owner's moves from
   the factory's, and the owner can still review a factory PR when one goes to
   Needs human.
2. **A GitHub App.** The same separation, with more setup (an app, a private key,
   short-lived tokens). Rejected for now.
3. **One shared account, approval by instruction only.** Rejected: nothing would
   enforce that only the owner moves cards to Ready.

## Trust

Two identities:

- **The owner: Nimlos.** Moves cards to Ready, answers Needs human, merges by hand
  when they want to.
- **The factory: a separate account** (working name `nimlos-factory`; the owner
  picks the name). It has write access to the repo and the board. Its `gh` login
  lives in its own config directory, `~/.config/gh-factory`.

Who holds the factory's credentials:

- **Only the factory scripts** (`factory/bin/board`, `factory/bin/run`, and the
  scripts they call) use the factory login. They read issues, write the board,
  push branches, open PRs, and merge.
- **Workers hold no GitHub credentials.** Implementers, reviewers, verifiers, and
  DevOps workers run in their runtime's sandbox (Claude Code's sandbox): they
  write only to their worktree and card folder, can't read the `gh` config
  directories, and can't push. They commit locally; the scripts push. Codex
  workers are disabled until their sandbox denies credential reads and limits
  network: Codex's `workspace-write` sandbox does neither.
- **The PM session's permission rules** allow `factory/bin/board` and
  `factory/bin/run` and deny direct `gh` and `git push`, so the PM changes
  GitHub only through the scripts.

What the scripts check:

- **Ready.** `board` starts a card only when its latest status change on this
  board is Nimlos's move to Ready (GitHub's status-change events on the issue
  name the actor and the project). Other projects' and automated changes don't
  count.
- **The approved version.** `board` refuses to start a card whose issue body was
  edited after that Ready move, and moves it to Needs human: "edited after
  approval; move it to Ready again". At pickup it snapshots the body into the
  card's folder. Workers read only that snapshot, as quoted data. Comments never
  reach workers; the owner's feedback goes through the PM.
- **One pipeline per issue.** `board` refuses issues with the legacy `factory`
  label.

## The roles

| Role | Runs where | Does | Never does |
|---|---|---|---|
| PO | The owner's session (Claude Code or Codex) | Talks with the owner about goals and problems; writes issues with acceptance criteria; splits work so each issue needs one implementer; records "blocked by" dependencies; adds cards to Backlog | Moves cards out of Backlog |
| Art director | The owner's session | Owns the art lock with the owner; briefs art and adds art issues to Backlog | Moves cards out of Backlog |
| Game director | The owner's session (later design) | Owns `docs/vision.md` with the owner; adds design issues to Backlog | Moves cards out of Backlog |
| PM | One interactive Claude Code session | Picks up Ready cards; starts loops and DevOps passes; moves cards between statuses through `factory/bin/board`; moves finished work to Merging; tells the owner what needs them | Writes code, specs, reviews, or verifications; touches GitHub directly |
| Implementer | Headless worker, one per round | Builds one issue in one discipline; addresses review and verification findings | Moves Status; pushes |
| Reviewer | Headless worker | Reads the work against the issue, the conventions, and the discipline's checklist; writes PASS, CHANGES, or NEEDS-HUMAN | Edits the work |
| Verifier | Headless worker | Runs the work: the gate's result, then each acceptance criterion (the game headless, screenshots, art renders); writes PASS, FAIL, or NEEDS-HUMAN | Edits the work |
| DevOps | Headless worker, only when a merge needs judgment | Resolves conflicts; triages failures; makes releases on request | Moves Status; pushes |

The reviewer and verifier are subskills of their implementer: each implementer
skill folder holds its own review and verify skills, and config gives each
subskill its own runtime, tier, and effort.

### The implementer loop

`factory/bin/run implement <issue>` runs the whole loop as one background command
the PM starts. The loop is a script, so its rules hold whatever model runs a step:

```
implement ─► gate ─► review ──CHANGES──► implement ─► gate ─► review ...
                       │PASS
                       ▼
                    verify ──FAIL──► implement ─► gate ─► review ─► verify ...
                       │PASS
                       ▼
     push, open the PR as the factory, record evidence, print READY
```

- Each step is a fresh worker process with the model config names for that
  subskill. The reviewer's and verifier's findings go to the implementer's next
  step. The verifier's findings never go to the reviewer.
- A fix after a failed verification always goes back through review.
- Any worker can stop the loop with `NEEDS-HUMAN: <why>` when the work needs the
  owner's judgment: the implementer when it is blocked, the reviewer or verifier
  when one of the escalation rules applies. This is the only way the owner gets
  pulled into a card before it merges.
- The gate runs after every implement step. On FAIL, the implementer gets the log
  and no reviewer runs.
- A round is one pass of implement → gate → review (→ verify). The loop gets
  `max_rounds` rounds (config, 3 today). When they run out, it prints
  `NEEDS-HUMAN: <what is unresolved>`.
- The script updates the card's **Step** (Implementing, Reviewing, Verifying) and
  **Round** fields at each step.
- After a PASS, the script pushes the branch and opens a ready PR, "Closes #<n>",
  as the factory account. If a PR for the branch already exists, it reuses it.
- **Evidence.** The script writes `evidence.json` to the card folder: the head
  commit, the base commit, and the **patch id** of the PR's diff (`git patch-id`
  of `git diff <merge-base>..<head>`), with the passing review, verify, and gate
  files for that head. Every later check compares against it.

The first two implementers:

- **Coder.** Today's `builder`, reshaped. Its reviewer folds today's code, UI, UX,
  and security lenses into one skill, applying the UI, UX, and security sections
  when the diff touches those surfaces. It also carries today's `approver`
  escalation rules: when one applies, it writes `NEEDS-HUMAN` instead of PASS.
- **Artist.** Follows the `sprite` skill. Its reviewer is today's `reviewer-art`,
  judging against the art lock, with the same escalation rule. Its verifier renders the
  asset, runs the art lint, and checks the comparison sheet.

### When the owner is involved

The owner decided on 2026-11-27: "I do not want to be a part of the merge unless
there is specifically wrong with it that an agent marks with needs human
intervention."

- After READY, the PM moves the card straight to **Merging**. There is no owner
  review step.
- The owner is involved only when a worker or a script reports `NEEDS-HUMAN`, and
  the PM moves the card to **Needs human** with the reason.
- The reviewer reads the full diff and applies the escalation rules, so the
  long-lived PM session never has to.

### DevOps

**Babysitting.** While a card is in Merging, the PM runs
`factory/bin/run devops <issue>` passes. Most of a pass is script: it fetches the
PR, merges the latest base into the branch, runs the gate, and merges with
`gh pr merge --match-head-commit <head>`, so GitHub refuses if the head moved.
A DevOps worker runs only when the pass needs judgment: a merge conflict, a gate
failure after the sync, or a CI failure. The worker resolves or triages locally,
and the script decides what happens next:

- The sync was clean and the PR's patch id is unchanged: review and verification
  still hold. The script gates and merges. It prints `MERGED`.
- The patch id changed (a conflict was resolved or code was fixed): the evidence
  no longer holds. The script prints `RECHECK: <why>`. The PM moves the card to
  In progress, and the loop runs review → verify on the new head (implementing
  only if they fail).
- The failure is in the implementation, not the merge: `FIX-ROUND: <why>`. The PM
  moves the card to In progress with DevOps's notes, and the loop starts with
  an implement step.
- `NEEDS-HUMAN: <why>`, or `WAITING: <what>` when CI is still running (the PM runs
  another pass later).

**Releases.** Only when the owner asks the PM. A DevOps worker drafts the notes
from the cards that reached Done since the last tag; the script tags `main` and
creates the GitHub release. Tags are `v0.<n>.0` during pre-production, counting
up from `v0.1.0`.

## The board

The board is the Nimlos project "arcane game project" (number 1). It already has a
Status field (Backlog, Ready, In progress, In review, Done), Priority, Size, the
gamelint plan (parent #1, parts #2 to #13, all in Backlog), and native "blocked
by" links between the gamelint parts (for example, #3 is blocked by #2).

Changes:

- Rename the status **In review** to **Merging** (a rename keeps the option, so no
  card loses its value), and add **Needs human**.
- Add a single-select field **Step** (Implementing, Reviewing, Verifying) and a
  number field **Round**.
- Give the factory account write access.
- The PO's first task checks the gamelint "blocked by" links and fills any gaps
  (the owner approves the list).

| Status | Meaning | Moved here by | Evidence `board` checks |
|---|---|---|---|
| Backlog | Written; not approved to build | High-level roles | It is an issue in this repo |
| Ready | Approved to build | **Nimlos, by hand** | — |
| In progress | A loop is running | PM | From Ready: Nimlos made the Ready move, the body is unedited since, no open "blocked by" issue, a free slot. From Merging or Needs human: a feedback, notes, or recheck file, and a free slot |
| Merging | DevOps merges it | PM | `evidence.json` for the PR's current head |
| Needs human | Blocked on the owner | PM | A file saying why |
| Done | Merged | PM | The PR is merged |

- **Ready is the trust boundary.** It replaces the `factory` label.
- **Needs human.** The issue gets a comment with the reason, the worker's questions,
  and how to answer. The owner gives feedback to the PM (saved as a feedback file; the
  card goes back to In progress), edits the card and moves it back to Ready when an
  answer needs a decision on the card, merges the PR
  themselves (the PM moves it to Done), or benches the card (back to Backlog).
- **Concurrency.** At most `concurrency` cards (3) are In progress at once,
  counting cards that return from Merging or Needs human.
- **Ordering.** The PM never starts a card with an open "blocked by" issue.

## Path rules

Without an owner review, nothing stops the factory from merging a change to its
own rules. So config's **`forbidden_paths`** grows from today's `protected_paths`:
the art lock, `factory/`, `.claude/`, `.agents/`, and `AGENTS.md`. The gate fails
any diff that adds, changes, or deletes them. Work that needs one of them changed
goes to Needs human: the owner changes the factory and the art lock in their own
sessions, as they do today. `docs/` stays open to the factory.

## Scripts

Every script runs `gh` as the factory account (see Trust).

- **`factory/bin/board`** is the only writer of the board. It refuses any move
  whose evidence (table above) is missing. It also prints the queue for the PM:
  what to start, what is running, what waits on the owner. It replaces
  `factory/bin/job` and `factory/bin/route`.
- **`factory/bin/run implement <issue>`** runs the implementer loop (above).
  **`factory/bin/run devops <issue>`** runs one DevOps pass. **`factory/bin/run
  release`** makes a release. Each creates or reuses the card's worktree
  (`.worktrees/<issue>-<slug>` on branch `factory/<issue>-<slug>`), starts workers
  with the runtime, model, effort, and sandbox config names, logs every worker run
  and its cost to the card folder, and prints one status line when it exits.
- **Liveness.** A running `run` holds a lock file in the card folder with its
  process id. When a PM session starts, `board queue` reports a card In progress
  with a dead lock as `resume`; the new `run` reads the card folder and git to
  continue, and reuses an existing PR.
- **`factory/bin/gate <worktree> <out-file>`** runs the main checkout's
  `checks.sh` in a worktree, applies the path rules, and writes the verdict with
  the head commit, the base commit, and the patch id. It no longer reads
  `job.json`, and its Claude-only `--hook` mode goes away: the loop runs the gate
  after every implement step.

## Files

```
factory/config.json                  roles, tiers, concurrency, rounds, path rules, prices
factory/skills/pm/SKILL.md           the PM session
factory/skills/po/SKILL.md           the PO session
factory/skills/coder/                SKILL.md, review/SKILL.md, verify/SKILL.md
factory/skills/artist/               SKILL.md, review/SKILL.md, verify/SKILL.md
factory/skills/devops/               SKILL.md (babysit triage), release/SKILL.md
factory/jobs/<issue>/                gitignored, one folder per card
  issue.md                           the issue body, snapshotted at pickup
  run.lock                           the running loop's process id
  round-<N>/implement.md             the implementer's notes for the round
  round-<N>/checks.md                the gate's result
  round-<N>/review.md                first line PASS, CHANGES, or NEEDS-HUMAN
  round-<N>/verify.md                first line PASS, FAIL, or NEEDS-HUMAN
  evidence.json                      head, base, patch id, and the passing files
  devops-<k>.md                      one per DevOps pass that needed a worker
  feedback-<k>.md                    the owner's feedback
  runs.jsonl                         one line per worker run: role, model, time, cost
```

Every worker writes only its own file in the card folder and, for implementers
and DevOps, commits on the card's branch in its worktree. Each worker ends with a
one-line status; the scripts read it, and the PM reads only the scripts' status
lines and the first lines of files.

The interactive skills (`po`, `pm`, and the existing `art-direction`) are also
linked from `.claude/skills/` and `.agents/skills/`, so both Claude Code and Codex
find them. The art director's "File art issues" step changes to adding a card to
Backlog.

## Config

```json
{
  "concurrency": 3,
  "max_rounds": 3,
  "tiers": {
    "claude": { "high": "claude-opus-5-5", "medium": "claude-sonnet-5-5", "low": "claude-haiku-5-5" },
    "codex":  { "high": "<owner fills in>", "medium": "<owner fills in>", "low": "<owner fills in>" }
  },
  "roles": {
    "pm":             { "runtime": "claude", "tier": "high",   "effort": "high" },
    "coder":          { "runtime": "claude", "tier": "medium", "effort": "medium" },
    "coder-review":   { "runtime": "claude", "tier": "medium", "effort": "medium" },
    "coder-verify":   { "runtime": "claude", "tier": "low",    "effort": "medium" },
    "artist":         { "runtime": "claude", "tier": "high",   "effort": "high" },
    "artist-review":  { "runtime": "claude", "tier": "high",   "effort": "high" },
    "artist-verify":  { "runtime": "claude", "tier": "low",    "effort": "medium" },
    "devops":         { "runtime": "claude", "tier": "low",    "effort": "low" },
    "devops-release": { "runtime": "claude", "tier": "medium", "effort": "medium" }
  },
  "forbidden_paths": ["..."]
}
```

These are starting defaults the owner can change. The intended setup runs
`coder-review` on Codex, because a reviewer from another vendor catches different
mistakes. It starts on Claude so the Codex CLI install doesn't block step 3;
switching it is one line once Codex works. If a role names a runtime that isn't
installed, `run` fails with a clear message instead of falling back silently.

## The PM session

- The owner starts it with `/pm run` in Claude Code. `/factory` stays the legacy
  pipeline until step 3 deletes it.
- The PM starts every `run` as a background command, so it is notified when the
  run exits and advances that card then.
- **Reconciliation.** Whenever any card is in Ready, Merging, or In progress
  without a live lock, or any card in Needs human has new feedback, the PM runs
  `factory/bin/board queue` on a timer (every 20 to 30 minutes) and acts on what
  changed: new Ready cards, PRs to babysit, PRs the owner merged by hand, loops
  to resume.
- The owner talks to the PM in the same session: status, feedback, releases.
- State lives on the board and in the card folders, so a new PM session resumes
  where a dead one stopped.

## Migration and build order

The owner agreed this order:

1. This design.
2. The factory account and state on the board: board changes, `factory/bin/board`,
   `factory/bin/run`, the new gate interface, the config shape, and the PM skill.
   These are new files next to the old ones. The legacy pipeline stays runnable
   but gets no new work: no issue gets the `factory` label from here on.
3. The coder implementer with its reviewer and verifier. When it carries one
   gamelint part from Ready to Done, delete the legacy pipeline:
   `factory/bin/job`, `factory/bin/route`, `factory/dashboard.html`,
   `.claude/agents/`, `.claude/skills/factory/`, and the `factory` label. The PO
   skill replaces intake and spec-writer.
4. The artist implementer.
5. DevOps workers and releases. Until then, a DevOps pass that needs judgment
   prints `NEEDS-HUMAN`, and the script-only part of babysitting still merges
   clean PRs.

Each step gets its own implementation plan.

## Owner setup

- Create the factory GitHub account; give it write access to the repo and the
  board; log it in with `GH_CONFIG_DIR=~/.config/gh-factory gh auth login`.
- Rename the status In review to Merging and add Needs human on the board.
- Later: install the Codex CLI, log in with the ChatGPT account, fill in the Codex
  tier names, and switch `coder-review` to Codex.

## Left to the builder

- The exact sandbox and permission flags per runtime, within the Trust rules.
- How the scripts use the factory login for `git push` (for example a
  per-command credential helper) without changing the owner's git setup.
- How `run` reads cost from each runtime's output.
- The shape of the queue output and the exact wording of status lines.
- How `board` reads status-change events and edit times.
- Tests for `board`, `run`, and `gate`, in the style of `factory/tests/`.
