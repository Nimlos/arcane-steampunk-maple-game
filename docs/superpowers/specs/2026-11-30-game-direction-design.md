# Game direction skill: design

Status: approved by the owner on 2026-11-30.

## Intent

The owner works alone and needs a game director the way they have an art director: a
collaborator in their own session that brings proposals with reasons, while the owner
decides. The factory roles design (`2026-11-27-factory-roles-design.md`) puts the game
director at the PO's level. It owns `docs/vision.md` with the owner and adds design cards
to Backlog. That design left the skill for its own session; this is it. It is also the
"game designer role" agreed after the art lock.

Agents build what the spec says, so a vague design produces a generic game. The game
director's job is to turn the owner's vision into decisions and short design documents
that a coder can build from and a verifier can check against.

## Goals

- A `/game-direction` skill that runs in the owner's session, like `/art-direction`.
- It owns `docs/vision.md`, section 1 and the game flow rules in
  `docs/pre-production.md`, and the design documents in `docs/design/`.
- One short design document per game system, with a fixed set of headings.
- It files design cards on the project board in Backlog, and `/art-direction` files
  art cards the same way.

## Non-goals

- A PO skill. The game director writes its own cards until the PO exists.
- The game flow rules checker. The game director writes the rules; a coder card builds
  the checker.
- Changes to the art lock. That stays with `/art-direction`.
- Factory changes. The skill runs in the owner's session, not as a worker.

## Anti-goals

- Weeks of documents before anything is playable. A design document is about a page.
- Settling what the owner hasn't decided. Lines marked **Open** or **Proposal** stay so
  until the owner says otherwise.
- Copying a specific existing game's names, characters, art, music, or levels.

## Approaches

The open choice was what the game director writes besides `docs/vision.md`.

- **A. Vision and cards only.** Light, but design detail scatters across issue bodies,
  and the XP curve, for example, lives in no one place an implementer can read.
- **B. Vision plus a short design document per system.** Cards link to their document.
- **C. Full eight-section design documents per system**, as in
  [Claude Code Game Studios](https://github.com/donchitos/claude-code-game-studios).
  Too heavy for one owner before a first playable; most numbers change after the first
  playtest.

The owner leaned to B or C. **Chosen: B, with C's eight headings as the checklist:**
C's structure at B's length. Each section is written only when the system needs it.

## The design

### The skill

`.claude/skills/game-direction/SKILL.md`, next to `/art-direction`, with the same rules:

- The owner approves; the skill proposes. A design document is a draft until the owner
  approves it, and its status line says so.
- One item at a time, one question at a time, and only questions that change the game.
  When the owner says "you choose", it chooses and says why.
- It never settles a line marked **Open** or **Proposal** on its own; it brings options
  with a recommendation.
- It keeps the game original.
- It commits once per approved item.

### What it owns

- `docs/vision.md`.
- Section 1 of `docs/pre-production.md` and its "Game flow rules" section.
- `docs/design/<system>.md`: one document per system.
- `docs/design/README.md`: the systems index. One row per system with its dependencies,
  its design order, and its status (draft or approved).

### The design document

About a page. Always these sections:

- **Overview**: what the system is, in two or three sentences.
- **Player feeling**: what the player should feel while using it.
- **Rules**: how it works.
- **Edge cases**: what happens at the limits and when things go wrong.
- **Dependencies**: which systems it needs and which need it.
- **Acceptance criteria**: what a verifier checks in a build.

When the system has numbers (most do in a grind RPG):

- **Formulas**: the math, with starting values.
- **Tuning knobs**: the values to tune, each pointing to the data file that will hold
  it, not to code.

A system goes deeper only when it earns it: combat and the XP curve likely will, the hub
town likely won't.

### The first session's agenda

In order, each item ending in a decision or a parked question:

1. The player fantasy.
2. Non-goals and anti-goals.
3. The systems map: break the game into systems, their dependencies, and a design order
   (the `docs/design/README.md` index).
4. The scope of the first playable.
5. Quest structure.
6. How many classes ship in the first playable.

### Cards

The skill shows the owner each issue's text before creating it. Then, as the owner's
account (Nimlos):

1. Create the issue with exactly one `implementer:<name>` label, acceptance criteria,
   and a link to its design document.
2. Add it to the project board and set its Status to Backlog.

The owner moves it to Ready. `/art-direction` drops `--label factory` (the new board
refuses that label) and files art cards the same way, with `implementer:artist`.

### Genre notes

A reference file in the skill folder, in our own words, on what a side-scrolling grind
RPG usually has and how it should feel, drawing on the MMO, action RPG, and platformer
notes in Claude Code Game Studios (MIT), credited to it. Ideas only, each to propose and
let the owner decide; never a copy of a specific game.

## Constraints

- `gh` in Claude's Bash acts as the work account unless run as
  `env -u GITHUB_TOKEN GH_CONFIG_DIR=/Users/emil/.config/gh-nimlos gh ...`; the skill
  says to check `gh api user --jq .login` prints `Nimlos` first.
- A card without a Status shows as "unknown status" in the PM's queue, so adding to the
  board must also set Backlog.
- The `implementer:coder` and `implementer:artist` labels come from
  `factory/bin/board setup`. Until it has run, the skill tells the owner to run it.
- The board is project 1 owned by Nimlos (`factory/config.json` `github.project`).

## Left to the builder

- The exact `gh` commands for adding to the board and setting Backlog, and where the
  shared card-filing steps live so both skills use one copy.
- The wording of the skill and the genre notes.
- Registering the skill in `.claude/skills/README.md` and `AGENTS.md`.
