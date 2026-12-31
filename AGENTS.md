# Arcane Steampunk

An original 2D side-scrolling grind RPG with an arcane steampunk world, built in
Go with [Ebitengine](https://ebitengine.org/). Nintendo Switch is the main
target and PC also runs it. The art is drawn as code with
[pixelaite](https://github.com/forsmark/pixelaite).

The project is in pre-production. Read these before you change anything:

- `docs/vision.md`: what the game is. Lines marked **Decided** are fixed; lines
  marked **Proposal** or **Open** still need the owner's decision.
- `docs/pre-production.md`: what is being researched and proved, and why.
- `docs/design/`: one design document per game system. It changes only through the
  `/game-direction` skill, with the owner.
- `.claude/skills/README.md`: the Ebitengine skills for rendering, shaders, and
  running the game headless.

Keep the game original. Use genres and mechanics freely, but never copy a
specific existing game's names, characters, art, music, or levels.

## Layout

- `assets/`: the game's art. See [Art](#art).
- `tools/art/`: the art runner that renders and lints `assets/`.
- `docs/art/style-guide.md`: the style guide, the index of the art lock.
- `docs/design/`: the game's design documents and their index, `README.md`.
- `docs/architecture/`: the studio and factory architecture as a Structurizr workspace.
- `spikes/`: throwaway builds that each answer one question. Each has a
  `README.md` with how to run it and what it found.
- `tools/pixelaite`: the pixelaite art tool, as a git submodule.
- `docs/superpowers/`: design specs and implementation plans.
- `setup/`: guides for setting up a machine, such as a Linux desktop for remote work.
- `factory/` and `.claude/agents/`: the software factory (see below).

## Set up a fresh checkout

You need Go 1.27 or later and Python 3.10 or later.

```sh
git submodule update --init                        # tools/pixelaite
python3 -m venv .venv && .venv/bin/pip install -r tools/art/requirements.txt
.venv/bin/python -m playwright install chromium    # watercolor sheets; the factory's gallery check
(cd tools/pixelaite/paint && npm ci)                # only for watercolor concept sheets
```

The validation checks need Go, the `.venv`, and the initialized submodule. Set them up
once, in the main checkout. In a worktree, skip this setup: the checks and the art
runner use the main checkout's `.venv` and submodule (see the `sprite` skill).

## Work in a worktree

Start each new session, in Claude Code or in Codex, in a new worktree on its own
branch:

```sh
git fetch origin
git worktree add .worktrees/<topic> -b <topic> origin/main
```

Work and commit only in that worktree, and keep the main checkout on `main`. A
worktree under `.worktrees/` that this session did not create belongs to another
session or to a factory job: leave it as it is.

Merge each branch into `main` through a pull request on GitHub, never with a local
merge.

## Run things

The project has no dev server. To see a visual change, run the game and capture
a frame:

```sh
cd spikes/01-layered-character
../../.venv/bin/python build.py      # art/*.lua -> game/assets/ and previews/
cd game && go run .                  # opens a window
go run . -screenshot "$TMPDIR/out.png"   # scripted input, saves one frame, exits
```

For scripted input, multi-frame runs, and golden images, use the
`run-ebitengine-app-headless` skill. Write screenshots outside the repo so they
are never committed.

## Monster and boss design

When the owner asks to brainstorm, design or revise a monster, variant or
boss of any rank, start with [`$enemy-design`](.agents/skills/enemy-design/SKILL.md).
Check the Monster Library for related forms and build on the owner's ideas.
Keep concept discussions at the design stage until the owner requests production.

For visual work, use [`$art-director`](.agents/skills/art-director/SKILL.md)
to guide the concept and [`$art-refinement`](.agents/skills/art-refinement/SKILL.md)
from the first pose through the 1× animation review beside the Traveller.

## Art

Art is drawn as code with pixelaite's `px.lua` and rendered by `tools/art/art.py`. An
asset is a folder under `assets/` with an `asset.json` (`{"kind": ..., "pole": "good" |
"evil" | "both"}`), a `sprite.lua`, and its committed `render.png`.

- **The art lock** sets the look of the whole game: `docs/art/style-guide.md`,
  `assets/palette.lua`, `assets/skeleton.lua`, `assets/kinds.json`, `assets/golden/`,
  and `assets/concept/`. It changes only through the `/art-direction` skill, with the
  owner. Factory jobs can't change it.
- **Human NPCs** follow [the NPC guide](docs/art/style-guide.md#human-npcs)
  and the `character-design` skill. Assign one asset per fresh artist session.
  Compare each person beside the Traveller and conductor at 1×.
- **New art** goes in `assets/sprites/<name>/` (creatures, props, tiles) or
  `assets/gear/<name>/` (gear). Follow the `sprite` skill.
- Sprites load the palette with `require("palette")`. Gear loads `require("skeleton")`
  and draws only its own layers, relative to the anchors.

```sh
.venv/bin/python tools/art/art.py render assets/gear/goggles    # render.png and preview.png
.venv/bin/python tools/art/art.py lint                          # every asset; writes nothing
.venv/bin/python tools/art/art.py preview assets/gear/goggles --out "$TMPDIR/goggles.png"
.venv/bin/python tools/art/art.py concept assets/concept/good   # watercolor, needs Chromium
```

`preview.png` is the comparison sheet: the new sprite next to the golden set, or gear
worn on the golden body. It is gitignored.

For owner-facing previews, use the [private review desk](docs/production/art-previews.md).
Publish from the artist worktree with `tools/art/review publish` and share the
revision link and review question privately. Factory jobs leave this to the studio.

## Validate

```sh
bash factory/checks.sh            # in the main checkout
bash ../../factory/checks.sh      # in a worktree under .worktrees/
```

For every Go module in the repo, it runs `gofmt -l`, `go vet`, `go build`, and
`go test`. It also parses every Python file, runs the art runner's tests, and runs the
art lint. It never rewrites files. Run it
before you commit.

## One deliverable per agent session

Across all disciplines, give each independent deliverable a fresh agent session.
If you could accept one result and send another back for revision, split the
assignment before work starts. Use separate factory cards for independent
deliverables. Sessions can run in parallel when their inputs are ready.

- Give each icon to a separate artist. Keep one creature's animation clips together.
- Give each sound effect or music cue to a separate audio agent. Keep the layers
  of one effect together.
- Give each independent gameplay change its own programmer session. Keep the
  implementation and its tests together.

If you receive a bundled assignment, flag it and propose the split before
starting. A lead can still coordinate the set and review the assembled result
as one studio delivery.

## Studio handoffs

For a new hunting ground, check the [regional hunting ranges](docs/production/world-map/levels.md#ordinary-hunts-and-risky-crossings).
In N02, start with the [Reed delta guide](docs/production/reed-delta/README.md)
for existing grounds, suggested levels and gaps.

For every new area, including towns and hunting grounds, involve the Audio
Director (`$audio-director`) at concept stage. Record music, ambience and
sound effects in the [shared area brief](docs/production/README.md#design-a-new-area)
before production planning.

Follow [hunting ground production](docs/production/README.md#hunting-ground-production)
for commissioned grounds. Share design questions through versioned briefs.
Only file approved work that one factory implementer can build, verify and
deliver in a PR. The Producer maintains one tracking epic per commissioned
ground outside the Ready queue. Keep existing review dependencies intact.

## Software factory

`/factory run` builds every open GitHub issue labeled `factory` through
intake → spec → build → gate → review → approve, one PR per issue. State is in
`factory/jobs/` (gitignored); `factory/bin/job` is its only writer. Checks:
`factory/checks.sh`. Dashboard: `cd factory && python3 -m http.server`, then
open http://localhost:8000/dashboard.html.

Each job works in its own git worktree, a full checkout of the repo at
`.worktrees/<job-id>` (gitignored). A tool run from the repo root that doesn't
read `.gitignore` sees those copies too; exclude `.worktrees/` in its config.

The factory is moving to a new flow, now in pilot: a Python coordinator works from the
GitHub project board. Start it with `make factory up`. For questions and feedback,
use `factory/bin/pm --chat` in a separate terminal with the PM permission rules. The PM
needs the factory account (see
`docs/superpowers/specs/2026-11-27-factory-roles-design.md`). The owner moves
cards to Ready, and no issue gets the `factory` label any more.
