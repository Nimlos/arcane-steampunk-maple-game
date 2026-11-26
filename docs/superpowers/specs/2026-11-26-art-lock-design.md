# Art lock: style lock, art director, pixel artist, and art reviewer

Status: ready for approval. Date: 2026-11-26.

## Intent

The project owner works alone, with agents standing in for a studio team. Before
the factory produces art in bulk, the look of the game must be locked, so every
sprite, from the friendliest town to the most corrupted cave, looks like it
belongs to the same universe.

Art can't be checked fully by a deterministic rule. So the lock is a set of
approved reference material, and new art is reviewed against it: by a linter
where a rule is possible, and by an agent's judgment where it isn't.

This is the first of three projects agreed on 2026-11-26. The game designer and
the playtester come after it and are out of scope here.

## The world thread

These rules come from the project owner and are the core of the style lock.

- "Good" and "evil" places describe how a place feels, not how much light it
  has. A good place can be dark, and an evil place can be bright.
- Brass and copper machinery and arcane power run through everything in the
  world. That shared material is what binds the world together.
- Every creature, prop, and building carries both ingredients. A region's mood
  shows in their **condition** and in **how they're used**. Examples from the
  owner: a well-made steampunk golem powered by arcane energy in a good place;
  a monster in an evil cave that is part creature and part machine.

Proposal, to confirm in the first art direction session:

| | Good places | Evil places |
|---|---|---|
| Metal | Polished brass, warm copper | Tarnished, green with verdigris, rusted iron |
| Runes | Clean teal and violet glow, carved with care | Cracked, leaking, a sicker glow (violet pushed toward magenta) |
| Machines | Built, tended, serving people | Fused with flesh, scavenged, broken |

## Goals

- A **style lock** the owner approves, in three layers:
  1. a written style guide with rules an agent can apply;
  2. watercolor concept sheets that show the feel at both mood poles;
  3. a golden pixel set: reference sprites at game size that every new sprite
     is compared against.
- An **art director** that works with the owner in a session to build and
  revise the lock, write briefs, and file art issues for the factory.
- A **pixel artist**: a skill the factory builder follows on art jobs, which
  runs the pixelaite loop against the lock.
- An **art reviewer**: a factory review step that judges new art against the
  lock, after a deterministic art lint has passed.
- The lock can only change through the art director with the owner. A factory
  job can never change it.

## Non-goals

- Designing regions, enemies, or classes. That belongs to the game designer
  project. The lock defines the two mood poles, not a region list.
- Producing the game's art. This project builds the lock and the roles. The
  only art it makes is the concept sheets and the golden set.
- Tilesets with autotile rules, sprite packing, and atlases.
- Animations beyond spike 1's stand and walk. The full animation list is
  **Open** in `docs/pre-production.md`.
- Audio, UI art, and illustrations for menus.

## Anti-goals

- **A lock that only lives in prose.** If the reviewer can only compare new
  art to adjectives, it rubber-stamps everything. The golden set is the
  primary reference; the guide explains it.
- **A reviewer that blocks on taste.** CHANGES is for art that breaks the
  world thread, the palette, or the golden set's rules. Taste goes in Notes.
- **Drift through the back door.** A factory job that edits the palette or a
  golden asset to make its own sprite pass defeats the lock.
- **Approval by the agent.** Nothing in the lock counts as approved until the
  owner says so.

## Constraints

- Pixel art is drawn with pixelaite's `px.lua` (Lua 5.4 through `lupa`).
  Concept sheets are drawn with pixelaite's watercolor mode (`paint.js`,
  p5.brush in headless Chrome through Playwright).
- Pixelaite renders only scripts inside its own `tools/pixelaite/assets/`
  folder, and its `render` command doesn't set a Lua `require` path. Spike 1
  worked around both with its own runner (`spikes/01-layered-character/build.py`).
- The watercolor mode needs Playwright and Chromium in `.venv`. Neither is
  installed today.
- Native resolution 640x360, scaled by whole numbers. Characters about 48 px
  tall. One light direction, top left (spike 1).
- Everything must render deterministically: same script, same pixels. The
  watercolor mode is deterministic on one machine; Chrome versions can differ.
- The owner is the only human. Their time goes to decisions only they can make.
- The factory may be changed freely. The installed version was an example, not
  something to keep in sync with upstream.

## Approaches

| Approach | Trade-off |
|---|---|
| **A. Skills plus a new factory reviewer.** Art director and pixel artist are skills. The factory's existing builder follows the pixel artist skill on art jobs. A new `reviewer-art` runs on an `art` surface. | Fewest moving parts. One builder handles code and art, guided by the skill. |
| B. Dedicated agents for each role, including a separate `builder-art`. | Sharper builder instructions, at the cost of teaching the orchestrator to pick a builder per job. |
| C. A separate art pipeline outside the factory. | Works without GitHub write access, but duplicates the factory's queue, rounds, and state. |

**Chosen: A**, by the owner. B stays the fallback if the shared builder
struggles with art.

A constraint that applies to every approach: the art director must run in the
owner's session. A factory subagent runs in the background and returns one
line, so it can't hold a conversation.

## Design

### 1. The style lock

All lock files live in the repo and are committed.

| Layer | Where | What it holds |
|---|---|---|
| Style guide | `docs/art/style-guide.md` | The world thread, the condition table, light direction, outline rule, shape language, value range, sprite sizes per kind, and the list of approved golden assets with their approval dates. |
| Master palette | one shared file under `assets/` (format is the builder's call) | Every colour the game may use, in named ramps, including the verdigris, rust, and corrupted rune ramps. Every sprite script loads it. Spike 1's palette in `skeleton.lua` is the starting point. |
| Concept sheets | `assets/concept/<name>/` | `paint.js` and its approved render. At least one sheet for the good pole and one for the evil pole, each showing a scene with a creature, a prop, and the environment. |
| Golden pixel set | `assets/golden/<name>/` | For each pole: a tile, a prop, and a creature (the good golem and the evil fused monster), each a `sprite.lua` and its approved render. Plus the layered character (below). |
| Character skeleton and golden character | `assets/golden/character/` | Spike 1's skeleton (canvas, frames, draw order, anchors) and its body, hat, coat, and sword, redrawn in the master palette, plus one piece of gear from the evil pole. The skeleton is the contract every gear job draws against. |

The style guide is the index: it names each golden asset and concept sheet and
what each one demonstrates.

### 2. Art director: `/art-direction` skill

`.claude/skills/art-direction/SKILL.md`. Runs in the owner's session.

What it does:

- **Build or revise the lock.** Drafts the style guide, the palette, the
  concept sheets, and the golden assets, one at a time. For each, it shows the
  owner the render, proposes, and revises. It writes "approved" next to an
  item in the style guide only when the owner approves it.
- **Brief an asset.** Turns an idea ("a tarnished steam rat for the sewers")
  into a written brief that names the mood pole, the golden assets to match,
  the palette ramps to use, and the size.
- **File art issues.** Turns briefs into GitHub issues labeled `factory`, worded
  so intake rates them with the `art` surface.

It follows the conversation rules of a good collaborator: proposals with
reasons, one question at a time, and nothing marked **Open** in
`docs/vision.md` settled without the owner.

### 3. Pixel artist: `sprite` skill

`.claude/skills/sprite/SKILL.md`. Used by the factory builder on art jobs, and
by the art director when it draws golden assets.

The loop is pixelaite's render, critique, edit loop, extended with:

- **Read the lock first:** the style guide, the master palette, and the golden
  assets for the brief's mood pole.
- **Critique against the lock,** not only pixelaite's checklist. Every
  iteration renders a comparison sheet: the new sprite next to the golden
  assets of the same pole, at 1x and enlarged.
- **Check the world thread:** does it carry brass or copper and the arcane, and
  does their condition match the pole?
- **Gear:** a gear job draws only its own layers against the locked skeleton,
  relative to its anchors, never to absolute pixels (spike 1's method). Its
  comparison sheet shows the gear worn on the golden body in every frame, so
  the critique judges the fit, not the item alone.
- **Stop rule:** pixelaite's limit of about 8 iterations; report what is still
  weak in `build.md`.

### 4. Art lint

A deterministic check, run by `factory/checks.sh`, so the gate fails a branch
before any reviewer sees it. It checks every sprite script in the repo for:

- only colours from the master palette;
- canvas size matching its kind in the style guide;
- the render being deterministic (render twice, same hash);
- for gear, spike 1's skeleton rules: the canvas and frame count match the
  skeleton, every layer is in the draw order, and no layer is empty in a frame;
- committed renders matching a fresh render of their script.

The art lint skips concept sheets (`paint.js`). They belong to the lock, so
only the art direction session makes them, and watercolor renders can differ
between Chrome versions. The gate and factory worktrees therefore never need
Node, Playwright, or Chromium.

The lint needs pixelaite's `px.lua`. A fresh worktree doesn't initialize the
`tools/pixelaite` submodule, so the render command or `checks.sh` must make
`px.lua` available there.

Spike art under `spikes/` is not linted: spikes are throwaway.

### 5. Art reviewer: `reviewer-art` agent

`.claude/agents/reviewer-art.md`, a factory review step in the same format as
the other reviewers (`VERDICT: PASS | CHANGES`, `## Summary`, `## Findings`,
`## Notes`).

- Routed by a new `art` surface: intake rates it when a change adds or changes
  a sprite or tile. `config.json` gets
  `"art": { "art": "opus" }` under `surface_reviewers`. Opus because the
  review is a visual judgment; the owner can lower it.
- Reads the style guide and the art lint result, then looks at the comparison
  sheet of each new sprite against the golden set.
- Uses CHANGES for: a broken world thread, a condition that contradicts the
  pole, a light direction or outline that breaks the guide, or a sprite that
  plainly doesn't sit with the golden set. Everything else goes in Notes.

`reviewer-ui` stops reviewing sprites and keeps screens, menus, and the HUD.

### 6. Factory changes

- `intake.md`: add the `art` surface and when to rate it.
- `config.json`: `surface_reviewers.art`; add the lock files to
  `protected_paths` (the style guide, the master palette, `assets/golden/*`
  including the character skeleton, and `assets/concept/*`). The gate then fails any job that modifies them.
- `builder.md`: on a job with the `art` surface, follow the `sprite` skill.
- `reviewer-ui.md`: hand sprites over to `reviewer-art`.
- `approver.md`: the existing escalation for art contracts stays.
- `AGENTS.md`: the lock, the two skills, the art lint, and the setup step for
  Playwright and Chromium.

### 7. Rendering outside pixelaite's folder

The game's art lives in the game repo, but pixelaite renders only inside its
own folder. The builder chooses between:

- a small change to pixelaite that accepts a script path and sets the Lua
  `require` path, kept in a fork that the submodule points at; or
- a runner in this repo, generalized from spike 1's `build.py`, that calls
  `px.lua` and the watercolor renderer directly.

Either way, one command renders any sprite or concept sheet in the repo, loads
shared Lua modules (the skeleton, the palette), and composites gear onto the
body for previews. Spike 1's `build.py` already does the loading, compositing,
and skeleton checks.

### 8. Decided while writing this up

These are the author's calls, made after a builder read the draft. The owner
can change any of them.

- **Gear is in scope from the start** (confirmed by the owner). Every piece of
  gear shows on the character, so gear is the bulk of the game's art, and a
  lock that can't judge it leaves the largest category unchecked.
- **Factory jobs never make watercolor.** Concept sheets are lock material,
  made only in the art direction session. The `art` surface covers sprites and
  tiles.
- **The player looks the same at both poles.** The player is the constant
  that walks through every region; the world around them changes.
- **Tile size and the master palette are settled in the first art direction
  session,** with the owner. Tile size is **Open** in `docs/pre-production.md`,
  and the golden tile can't be drawn without it.

## Order of work

1. Setup: Playwright and Chromium, and the render command (section 7).
2. The master palette and the art lint (sections 1 and 4).
3. The two skills (sections 2 and 3).
4. The first art direction session with the owner: style guide, concept
   sheets, golden set. This is spike 3 from `docs/pre-production.md`.
5. The art reviewer and factory changes (sections 5 and 6).
6. One trial art issue through the factory, read end to end by the owner.

## Left to the builder

- The palette file format and how sprite scripts load it.
- Which rendering route to take in section 7.
- The art lint's language and command name, as long as `checks.sh` runs it.
- The comparison sheet's layout.
- Exact wording of the skills and the agent, within the rules above.
