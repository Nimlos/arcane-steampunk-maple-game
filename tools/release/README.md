# Desktop playtest candidates

The release owner chooses the game commit and an unused `vX.Y.Z-rc.N`. Keep
`v0.1.0-rc.1` reserved. Its existing draft targets
`d5d55c7660c2a5aee0a51aa0bee1d56b4bc67acd`. Never rerun or replace it.

## Before dispatch

1. Confirm the workflow has landed on main. Check that the repository allows
   GitHub Actions and a draft job with `contents: write`. Verify that the
   chosen version is absent from tags, drafts and published releases.
2. Fetch origin/main. Select a full 40-character commit SHA reachable from it.
   Review PLAYTEST.md at the workflow revision for that version of the game.
   Record the game SHA and the workflow SHA separately.
3. In GitHub Actions select **Desktop playtest candidate**, choose **main**
   and enter the approved version and game SHA. A run on another branch skips
   both jobs. Only dispatch when the owner has selected a new RC.

### Dispatch settings

- **Title** sets the draft title. The workflow appends the version.
- **Notes** adds release-specific text before the guide. The draft job checks
  the complete notes against the dispatch inputs and the pinned guide.
- **Artwork** defaults to **brass**. The selected game must embed the exact
  `internal/uiparts/brass-ui.png` from its own approved brass study. All
  three ZIPs are checked after extraction. Use **legacy** only for commits
  predating that package. No loose asset folder is required.
- **Visual reference** optionally names a full, previously reviewed main
  commit with the same menu design. Supply it to catch pixel changes between
  releases. Leave it empty for a new design and review the resulting images
  before choosing that commit as a reference. A reference never changes the
  game being packaged.

### Screenshot checks

The gameplay tests and gamelint run separately from visual checks. The
headless replay and `--release-screenshots` both use the pumping station,
even on builds that open at Central Station during normal play. For games
with the menu, the replay captures gameplay, Character and Inventory at
640×360. It checks all three frames are distinct. With a visual reference it
also compares RGB pixels exactly against the same replay at that commit.
Review the **ui-reference** artifact, including diff images on failure.

For commits with `cmd/game/release_capture.go`, read-only Windows x64, Intel
Mac and Apple Silicon jobs each verify the bundle, launch the matching
packaged executable in an otherwise empty directory, then compare its three
frames against the headless replay. Allow up to two channel levels of native
rounding per RGB pixel. Screenshots are Actions artifacts for seven days.
A failure blocks drafting. Historical games without the capture command get
a workflow warning and skip the native jobs. Games predating the menu can
only use legacy mode without a visual reference. Check those builds by hand.

To reproduce the native step, extract the candidate, create an empty output
directory, then run `./Arcane --release-screenshots /path/to/output` (use
`Arcane.exe` on Windows). This runs a fixed sequence and exits. Existing
PNG files are never overwritten. For a local Linux comparison run
`bash tools/release/capture.sh /path/to/game /tmp/reference` from the pipeline
checkout and `.venv/bin/python tools/release/visual.py /tmp/reference`.

The read-only build job pins the pipeline checkout to the workflow commit and
the game checkout to the selected SHA. It tests that game and packages a fresh
Git archive of the same commit. Later changes on main cannot change the build.
The draft job downloads only this attempt's artifact. It loads the reviewed
draft helper and guide at the workflow SHA via the contents API. It never
checks out the game or runs the downloaded programs.

## Reproduce locally without a release

Use a fresh Linux x64 checkout of the workflow commit with fetched origin/main,
Go 1.27.5, Python 3.10+, Node, npm and the Ubuntu packages listed in
`.github/workflows/candidate.yml`. The version below is a local fixture.
Use a scratch checkout without existing changes.

```sh
set -eu
git fetch origin
export GOTOOLCHAIN=local
revision=f57fd5e74ec989e634636e5f1f16d628f8ff33a3
version=v0.0.0-rc.999
tmp=$(mktemp -d)
python3 -m unittest discover -s tools/release
go test -tags releasecheck ./tools/release
git worktree add --detach "$tmp/game" "$revision"
(
  cd "$tmp/game"
  git submodule update --init
  python3 -m venv .venv
  .venv/bin/pip install -r tools/art/requirements.txt
  .venv/bin/playwright install --with-deps chromium
  (cd tools/pixelaite/paint && npm ci)
  bash factory/checks.sh
  make gamelint
)
python3 tools/release/package.py "$version" "$revision" "$tmp/packages"
(cd "$tmp/packages" && sha256sum -c SHA256SUMS)
```

Run the Python tests with the art virtual environment for the screenshot fixtures.
The Python fixtures mock every release API call. The Go fixtures exercise both
Mac architectures, a damaged signed page, the Windows GUI build and a Windows
console build that must fail. The packager reads back the bytes, metadata and
file modes in each ZIP before checking the extracted executable.

## Verify the draft and recover from failures

Download all four draft assets into a clean directory. Run
`sha256sum -c SHA256SUMS`. Expect exactly three versioned ZIPs for
`darwin-arm64`, `darwin-amd64` and `windows-amd64`. Compare each REVISION.txt
with the selected RC, full game commit and Go version. Check PLAYTEST.md
against the workflow commit. Verify that the release targets the selected
commit, remains a draft prerelease and has the expected notes.

- **Failed checks or build.** Fix the cause and rerun all jobs after checking
  that the RC is still unused. The writer requires the same attempt's bundle.
- **Upload error or uncertain API result.** Inspect drafts, releases and tags.
  Leave any partial draft unpublished. Record its URL and use a fresh RC for
  the replacement. Never overwrite assets or move tags.
- **Regression.** Direct testers to the last verified build. Record the
  affected version and symptoms. Prepare a new RC from a known good commit.

## Native sign-off

For each candidate record its version, both SHAs, run URL, tester, OS,
controller, results and known issues. The release owner reviews this record
and separately approves publication. This workflow never publishes.

| Device | Launch | Controller | Change rooms | Choose skill | Restart |
|---|---|---|---|---|---|
| Apple Silicon | Pending | Pending | Pending | Pending | Pending |
| Intel Mac | Pending | Pending | Pending | Pending | Pending |
| Windows x64 | Pending | Pending | Pending | Pending | Pending |

Local rehearsal for #131 used game commit `f57fd5e` and Go 1.27.5 on Linux
x64. All three archives passed format, metadata and checksum checks. The
draft API was simulated. Hosted execution and native play remain pending.
