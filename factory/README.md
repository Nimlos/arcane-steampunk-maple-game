# Software factory

The factory builds the cards on the
[project board](https://github.com/users/Nimlos/projects/1), one pull request per card.

## Start the factory

1. From the repo root, run `make factory up`. It opens the PM session, which watches
   the board.
2. On the board, move a card to **Ready**. Only the owner can do this: the PM skips a
   card that anyone else moved there.

The PM builds the card and merges its pull request. If the card needs you, it moves to
**Needs human**.

The factory runs on macOS and Linux. It runs the code it checks in a sandbox: macOS's
`sandbox-exec`, or `bubblewrap` on Linux (`sudo apt install bubblewrap socat`). On Linux,
the capture step needs a window server: with no display, as over SSH, `make factory up`
starts the PM under `xvfb-run`.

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

When Codex reports a usage limit, the PM holds artist work until a minute after
the CLI's local reset time, or for 30 minutes if the message gives no usable
time. The deadline lives in factory/jobs/codex-retry-at. Coder jobs continue
under the normal concurrency limit. Interrupted cards stay In progress.
The PM resumes the unfinished round and checks the branch again. A changed
head invalidates previous review evidence. If drawing was interrupted before
DONE, the scratch copy is discarded and that step starts over.

For a card already in Needs human with “artist-review gave no verdict”, give
the PM the feedback `retry review` to recheck the existing work and restart
review. Feedback requesting a change still goes to the artist.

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
    pm{{"PM session"}}

    subgraph scripts["Factory scripts"]
        boardcmd["board"]
        loop["run implement"]
        devops["run devops"]
    end

    subgraph workers["Sandboxed workers"]
        implementer{{"Implementer<br/>Claude coder or Codex artist"}}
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
