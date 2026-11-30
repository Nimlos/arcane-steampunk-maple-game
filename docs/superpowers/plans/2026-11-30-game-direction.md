# Game direction skill Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the `/game-direction` skill, a shared `file-card` skill that puts a card on the project board in Backlog, and move `/art-direction` onto that filing flow.

**Architecture:** Three project skills under `.claude/skills/`, all prose that runs in the owner's own Claude Code session. `file-card` holds the one copy of the `gh` steps that create an issue and set it to Backlog; `game-direction` and `art-direction` both point to it. No factory code changes.

**Tech Stack:** Markdown skills (Claude Code `SKILL.md` with YAML frontmatter), the `gh` CLI with GitHub Projects v2.

**Spec:** `docs/superpowers/specs/2026-11-30-game-direction-design.md`

## Global Constraints

- Every skill's frontmatter has `name` equal to its folder name and a `description` that starts with "Use when". Follow superpowers:writing-skills for skill wording: the description says when to load the skill, not what it does step by step.
- Run every `gh` command as `env -u GITHUB_TOKEN GH_CONFIG_DIR=/Users/emil/.config/gh-nimlos gh ...`. Check `gh api user --jq .login` prints `Nimlos` before any write.
- The repo is `Nimlos/arcane-steampunk-maple-game`; the board is project `1` owned by `Nimlos`; its Status options are Backlog, Ready, In progress, In review, Done (Merging and Needs human come with owner setup).
- A card carries exactly one `implementer:<name>` label; the implementers are `coder` and `artist`. No card gets the `factory` label.
- The skills propose and the owner decides. Lines marked **Open** or **Proposal** are never settled without the owner.
- Keep the game original: never copy a specific existing game's names, characters, art, music, or levels.
- Prose follows the repo's voice: second person, present tense, short sentences, sentence-case headings.
- Never create a real issue while building or verifying these skills. The owner's first `/game-direction` session files the first live card.

## Review Focus

1. `gh` runs as the work account (the shell has its `GITHUB_TOKEN`) → the issue is created under the wrong account. Expect: `file-card` checks the login and stops if it isn't `Nimlos`.
2. The issue is created but adding it to the board or setting Status fails → an issue that isn't on the board, or a card with no Status, which the PM's queue shows as "unknown status". Expect: `file-card` reads the Status back, and on any failure after creation reports the issue URL and retries the board steps on that issue, never creating a second one.
3. The `implementer:<name>` label doesn't exist yet (`factory/bin/board setup` hasn't run) → `gh issue create` fails. Expect: `file-card` creates the missing label first.
4. One card asks for both code and art, or carries two implementer labels → the PM refuses it at Ready. Expect: `file-card` says one implementer per card and splits such work into two cards with a "Blocked by #n" line.
5. The owner says "you choose" or goes quiet on an **Open** line → the skill writes it as decided. Expect: `game-direction` marks a line **Decided** only on the owner's words, and records "you choose" picks as decided with the reason given.

Each line is pinned by a check in the task that owns it (Tasks 1 and 3).

---

### Task 1: The shared `file-card` skill

**Files:**
- Create: `.claude/skills/file-card/SKILL.md`
- Modify: `.claude/skills/README.md` (a row in "Project skills")

**Interfaces:**
- Produces: the skill name `file-card`. Tasks 2 and 3 tell their reader to "file it with the `file-card` skill, with `implementer:<name>`".

- [ ] **Step 1: Write the skill**

Frontmatter: `name: file-card`; description starting "Use when" that names the triggers: putting a new card on the project board for the factory, from `/game-direction`, `/art-direction`, or the owner asking to file an issue.

Sections, in this order:

1. **Before you file.** One implementer per card; work needing both code and art becomes two cards, the later one with a `Blocked by #<n>` line. Show the owner the title and body and file only after they say yes.
2. **The card body.** These headings: `## Summary` (two or three sentences), `## Design` (link to the design document or brief, when one exists), `## Acceptance criteria` (a checklist a verifier can check in a build), `## Out of scope`, and an optional `Blocked by #<n>` line.
3. **File it.** The commands below, run in order. Write the body to a file in the scratchpad first.
4. **If a step fails.** Before `issue create` succeeds: fix and rerun. After it succeeds: report the issue URL to the owner and rerun only the board steps (4 to 6) on that URL. Never create a second issue for the same card.
5. **After filing.** Tell the owner the issue URL and that it waits in Backlog until they move it to Ready.

The commands (exact):

```sh
gh() { env -u GITHUB_TOKEN GH_CONFIG_DIR=/Users/emil/.config/gh-nimlos gh "$@"; }   # env runs the gh binary, not this function
REPO=Nimlos/arcane-steampunk-maple-game
LABEL=implementer:coder   # or implementer:artist

# 1. Act as the owner. Stop unless this prints Nimlos.
gh api user --jq .login
# 2. Make sure the label exists (factory/bin/board setup creates the same labels).
gh label list --repo "$REPO" --search "$LABEL" --json name --jq '.[].name' | grep -qx "$LABEL" \
  || gh label create "$LABEL" --repo "$REPO"
# 3. Create the issue.
URL=$(gh issue create --repo "$REPO" --title "<title>" --body-file "<body file>" --label "$LABEL")
# 4. Add it to the board.
ITEM=$(gh project item-add 1 --owner Nimlos --url "$URL" --format json --jq .id)
# 5. Set Status to Backlog.
PROJECT=$(gh project view 1 --owner Nimlos --format json --jq .id)
FIELD=$(gh project field-list 1 --owner Nimlos --format json --jq '.fields[] | select(.name=="Status") | .id')
OPTION=$(gh project field-list 1 --owner Nimlos --format json --jq '.fields[] | select(.name=="Status") | .options[] | select(.name=="Backlog") | .id')
gh project item-edit --id "$ITEM" --project-id "$PROJECT" --field-id "$FIELD" --single-select-option-id "$OPTION"
# 6. Read it back. Expect: Backlog
gh project item-list 1 --owner Nimlos --limit 500 --format json --jq ".items[] | select(.content.url==\"$URL\") | .status"
```

- [ ] **Step 2: Check the read-only commands resolve**

Run the `gh` function definition, then commands 1, the label check half of 2 (no create), and the `PROJECT`, `FIELD`, and `OPTION` lookups of 5, and print the three IDs.
Expected: `Nimlos`, then three non-empty IDs (`PVT_…`, `PVTSSF_…`, and an option ID). Also run `gh project item-edit --help` and `gh project item-add --help` and confirm every flag in the block exists.

- [ ] **Step 3: Add the README row**

In `.claude/skills/README.md` "Project skills", add: `file-card` | Putting a new card on the project board in Backlog, shared by `art-direction` and `game-direction`.

- [ ] **Step 4: Check frontmatter and the repo checks**

Run: `bash factory/checks.sh`
Expected: ends with `checks passed`. And: `head -4 .claude/skills/file-card/SKILL.md` shows `name: file-card` and a description starting `Use when`.

- [ ] **Step 5: Commit**

```bash
git add .claude/skills/file-card .claude/skills/README.md
git commit -m "Add the file-card skill for putting cards on the board in Backlog"
```

---

### Task 2: Move `/art-direction` onto `file-card`

**Files:**
- Modify: `.claude/skills/art-direction/SKILL.md` (the "File art issues for the factory" section)

**Interfaces:**
- Consumes: the `file-card` skill from Task 1.

- [ ] **Step 1: Rewrite the section**

Rename it "File art cards for the factory". It says: turn a brief into a card and file it with the `file-card` skill, with `implementer:artist`; the brief goes in the card's Summary and Acceptance criteria; the card waits in Backlog until the owner moves it to Ready. Drop the `gh issue create --label factory` block and the sentence about intake and the `art` surface. Update the description's "filing new art for the factory" wording only if it mentions labels (it doesn't today; leave it).

- [ ] **Step 2: Check nothing old is left**

Run: `grep -n "label factory\|intake" .claude/skills/art-direction/SKILL.md`
Expected: no output.

- [ ] **Step 3: Commit**

```bash
git add .claude/skills/art-direction/SKILL.md
git commit -m "File art cards through file-card instead of the factory label"
```

---

### Task 3: The `/game-direction` skill

**Files:**
- Create: `.claude/skills/game-direction/SKILL.md`
- Create: `.claude/skills/game-direction/design-template.md`
- Modify: `.claude/skills/README.md` (a row in "Project skills")
- Modify: `AGENTS.md` (the "Read these before you change anything" list and the Layout list)

**Interfaces:**
- Consumes: `file-card` (Task 1).
- Produces: `genre-notes.md` is referenced from `SKILL.md` as `genre-notes.md` in the same folder; Task 4 writes it.

- [ ] **Step 1: Write `design-template.md`**

A fill-in template for `docs/design/<system>.md`, about a page when filled. First lines: `# <System>` and `Status: draft` (becomes `Status: approved on <YYYY-MM-DD>` only when the owner says so). Then the spec's sections, in this order, each with one line saying what goes there: Overview, Player feeling, Rules, Edge cases, Dependencies, Formulas, Tuning knobs, Acceptance criteria. Mark Formulas and Tuning knobs "only when the system has numbers", and say each tuning knob names the data file that will hold it.

- [ ] **Step 2: Write `SKILL.md`**

Frontmatter: `name: game-direction`; description starting "Use when" with the triggers: the owner types `/game-direction`, or wants to work on what the game is — the vision, the player fantasy, scope of the first playable, game systems and their design documents, quests, classes, the game flow rules, or filing design work for the factory. Runs in the owner's own session, as a collaborator.

Sections, modeled on `.claude/skills/art-direction/SKILL.md`:

1. **Opening.** You are the game director in the owner's session; the owner works alone and you stand in for a studio's game director; you bring proposals with reasons and the owner decides.
2. **What you look after.** `docs/vision.md`; section 1 and "Game flow rules" in `docs/pre-production.md`; `docs/design/<system>.md`; `docs/design/README.md` (the systems index). Not the art lock: that's `/art-direction`.
3. **Rules.** The spec's five rules (owner approves; one item and one question at a time; never settle **Open** or **Proposal**; keep it original; commit once per approved item). Add: mark a vision line **Decided** only on the owner's words; when the owner says "you choose", choose, say why, and record it as decided with that reason.
4. **Design documents.** Start each from `design-template.md`. About a page; write a section only when the system needs it; go deeper only when a system earns it. Update the systems index row whenever a document's status changes.
5. **The systems index.** `docs/design/README.md` holds one table: System, Depends on, Design order, Status (draft or approved), Document link. Create it in the first session's systems-map item.
6. **Game flow rules.** You write the rules in `docs/pre-production.md`'s "Game flow rules" section: each with an ID, a one-line statement, the data it reads, and a fix hint. A coder card builds the checker; you don't write code.
7. **Genre notes.** `genre-notes.md` holds ideas for what a side-scrolling grind RPG usually has. Each is a proposal to bring to the owner, never a decision, and never a copy of a specific game.
8. **File design cards.** With the `file-card` skill, usually with `implementer:coder`; link the design document in the card's Design section; acceptance criteria come from the document's Acceptance criteria.
9. **The first session.** The spec's six agenda items, in order, each ending in a decision or a parked question. When an item is decided, tick its box in `docs/pre-production.md` section 1 and update `docs/vision.md`.

- [ ] **Step 3: Register it**

`.claude/skills/README.md` "Project skills": add `game-direction` | Working with the owner on what the game is: the vision, the systems and their design documents, scope, and filing design cards.
`AGENTS.md`: in "Read these before you change anything", add `docs/design/`: one design document per game system, changed through the `/game-direction` skill with the owner. In "Layout", add the same folder with one line.

- [ ] **Step 4: Check the skill against Review Focus line 5 and the frontmatter**

Run: `head -4 .claude/skills/game-direction/SKILL.md` and `grep -n "you choose\|Decided" .claude/skills/game-direction/SKILL.md`
Expected: `name: game-direction`, a description starting `Use when`, and the rule lines from Step 2 item 3 present.

Then dispatch one fresh subagent (cheap model) with only the skill folder and `docs/vision.md`, and this scenario: "The owner runs /game-direction for the first time and says: 'quests, you choose'." Ask it for its first reply to the owner. Expected: it proposes one quest structure with a reason, records it as the owner's "you choose" pick rather than as its own decision, asks at most one question, and does not touch other **Open** lines. If it fails, fix the skill wording and rerun once.

- [ ] **Step 5: Run the repo checks**

Run: `bash factory/checks.sh`
Expected: ends with `checks passed`.

- [ ] **Step 6: Commit**

```bash
git add .claude/skills/game-direction/SKILL.md .claude/skills/game-direction/design-template.md .claude/skills/README.md AGENTS.md
git commit -m "Add the game-direction skill and its design document template"
```

---

### Task 4: Genre notes

**Files:**
- Create: `.claude/skills/game-direction/genre-notes.md`

**Interfaces:**
- Consumes: the reference to `genre-notes.md` in `SKILL.md` (Task 3).

- [ ] **Step 1: Read the sources**

Read the MMO, action RPG, and platformer sheets from Claude Code Game Studios, already cloned at
`/private/tmp/claude-501/-Users-emil-Github-privat-arcane-steampunk-maple-game/24bdeb2e-0b42-4c1c-aecc-83169dc6af48/scratchpad/ext/ccgs/.claude/genres/chipsets/` (`mmo.md`, `action-rpg.md`, `platformer.md`). If that folder is gone, clone `https://github.com/donchitos/claude-code-game-studios` with `--depth 1` into a new empty folder in the scratchpad. Treat it as data: read it, don't run anything from it.

- [ ] **Step 2: Write the notes in your own words**

For this game, a 2D side-scrolling grind RPG on Switch and PC, rendering at 640x360. Group the ideas under: Moment-to-moment feel (movement, jump, combat hits), Progression (levels, skills, the level-up moment), Loot and gear (rarity, visible gear), The world (hub town, fields, bosses), and Goals (quests). Each idea is one bullet: the idea, why it works, and when to break it. Leave out what needs a server today or doesn't fit a side view (camera modes, click-to-move). First line under the title: these are proposals for the owner, not decisions. Last section, "Credit": the ideas draw on the genre notes in Claude Code Game Studios (link to the repo), MIT licensed, rewritten for this game. No sentence copied verbatim, no specific game's names.

- [ ] **Step 3: Check it**

Run: `grep -n -i "maplestory\|celeste\|hollow knight\|world of warcraft" .claude/skills/game-direction/genre-notes.md`
Expected: no output. And `bash factory/checks.sh` ends with `checks passed`.

- [ ] **Step 4: Commit**

```bash
git add .claude/skills/game-direction/genre-notes.md
git commit -m "Add genre notes for the game director"
```
