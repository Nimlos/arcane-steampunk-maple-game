# Arcane Steampunk

An original 2D side-scrolling grind RPG with an arcane steampunk world, built in
Go with [Ebitengine](https://ebitengine.org/). Nintendo Switch is the main
target and PC also runs it. The art is drawn as code with
[pixelaite](https://github.com/forsmark/pixelaite).

The project is in pre-production. Read these before you change anything:

- `docs/vision.md`: what the game is. Lines marked **Decided** are fixed; lines
  marked **Proposal** or **Open** still need the owner's decision.
- `docs/pre-production.md`: what is being researched and proved, and why.
- `.claude/skills/README.md`: the Ebitengine skills for rendering, shaders, and
  running the game headless.

Keep the game original. Use genres and mechanics freely, but never copy a
specific existing game's names, characters, art, music, or levels.

## Layout

- `spikes/`: throwaway builds that each answer one question. Each has a
  `README.md` with how to run it and what it found.
- `tools/pixelaite`: the pixelaite art tool, as a git submodule.
- `docs/superpowers/`: design specs and implementation plans.
- `factory/` and `.claude/agents/`: the software factory (see below).

## Set up a fresh checkout

You need Go 1.27 or later and Python 3.10 or later.

```sh
git submodule update --init                        # tools/pixelaite
python3 -m venv .venv && .venv/bin/pip install lupa pillow
```

The validation checks need only Go and Python. The submodule and the virtual
environment are for rebuilding art.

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

## Validate

```sh
bash factory/checks.sh
```

For every Go module in the repo, it runs `gofmt -l`, `go vet`, `go build`, and
`go test`. It also parses every Python file. It never rewrites files. Run it
before you commit.

## Software factory

`/factory run` builds every open GitHub issue labeled `factory` through
intake → spec → build → gate → review → approve, one PR per issue. State is in
`factory/jobs/` (gitignored); `factory/bin/job` is its only writer. Checks:
`factory/checks.sh`. Dashboard: `cd factory && python3 -m http.server`, then
open http://localhost:8000/dashboard.html.

Each job works in its own git worktree, a full checkout of the repo at
`.worktrees/<job-id>` (gitignored). A tool run from the repo root that doesn't
read `.gitignore` sees those copies too; exclude `.worktrees/` in its config.
