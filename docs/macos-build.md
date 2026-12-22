# Build the game for macOS

The Linux desktop builds the game for the Mac. One command builds the latest `main`
revision for Apple silicon (`arm64`) and Intel (`amd64`) Macs, checks each binary, and
publishes the build in a folder outside the source checkout. The remote launcher,
[`arcane_play`](../setup/linux-desktop.md#play-the-latest-main-on-the-laptop), runs
this command and uses the folder it prints. Both architectures start at
[Central Station](production/caelbridge-expedition/playtest.md) by default.
Run `ARCANE_EXPEDITION=pump arcane_play` for the
[pumping station](box-playtest.md).

## Build

From any checkout of the repo, on the desktop:

```sh
make macos                       # or: go run ./cmd/macbuild
```

The command does this, in order, and stops at the first step that fails:

1. **Fetch.** `git fetch origin main` updates `origin/main`, on every run. The
   checkout's own branch, working files, and uncommitted changes are never built, and
   there is no option to build any other revision, so a successful run is always of the
   latest `main`.
2. **Resolve the revision.** It resolves `origin/main` to one full commit hash.
3. **Export.** It writes that commit's files, with `git archive`, into a staging folder
   in the output folder.
4. **Build.** It runs `go build -trimpath ./cmd/game` in the exported copy, once per
   architecture, with `GOOS=darwin`, `GOARCH=arm64` or `amd64`, and `CGO_ENABLED=0`.
   The `go` on the `PATH` picks the toolchain from the `go` line in `go.mod`, the
   project's toolchain, and the build records the version it used.
5. **Verify.** It reads each binary's Mach-O header and fails unless the CPU matches the
   architecture it asked for and the file is an executable. An `arm64` binary must also
   carry a code signature, because macOS on Apple silicon refuses to start one without
   it. The Go linker adds an ad-hoc signature.
6. **Publish.** It moves the staging folder to `<out>/<revision>/` and only then points
   the `<out>/latest` link at it.

The game's data is embedded in the binary, so each binary is the whole game.

### Options

| Flag | Default | Meaning |
|---|---|---|
| `-out` | `~/.cache/arcanesteampunk/macos` | Output folder. It must be outside the checkout. |
| `-arch` | `arm64,amd64` | The architectures to build, separated by commas. |
| `-repo` | `.` | A path inside the source checkout. |

With `make`, pass flags as `make macos MACBUILD_FLAGS="-arch arm64"`.

## Output

On the default output folder, `~/.cache/` is `$XDG_CACHE_HOME` when that is set.

```text
~/.cache/arcanesteampunk/macos/
  status.json                      # the outcome of the most recent run
  latest -> <revision>             # the last good build
  <revision>/
    build.json                     # revision, ref, Go version, time, sha256 per binary
    game-darwin-arm64
    game-darwin-amd64
```

`build.json` names the exact commit:

```json
{
  "revision": "29432fdc14a177c9898d0095c70ec78265eeabf4",
  "ref": "origin/main",
  "package": "./cmd/game",
  "go_version": "go1.27.5",
  "built_at": "2026-12-14T13:21:20Z",
  "binaries": [
    {"arch": "arm64", "file": "game-darwin-arm64", "sha256": "…"},
    {"arch": "amd64", "file": "game-darwin-amd64", "sha256": "…"}
  ]
}
```

The command refuses an output folder inside the checkout, or inside the main checkout
when it runs in a worktree, and writes nothing there.

## Success and failure

| | Success | Failure |
|---|---|---|
| Exit code | `0` | `1` |
| stdout | The published folder, `<out>/<revision>`, alone | Nothing |
| stderr | Progress, then `macbuild: ok darwin/<arch> …` per binary | `macbuild: FAILED at <step> (revision <hash>): <cause>`, with the compiler output for a build failure |
| `status.json` | `"ok": true`, the revision and folder | `"ok": false`, the revision it tried, if any, and the error (but see below) |
| `latest` | Points at the new build | Unchanged |

A failed run never publishes. It removes its staging folder, leaves every earlier build
and the `latest` link as they were, and doesn't create `<out>/<revision>` for the
revision that failed. A consumer such as the launcher must check the exit code and use
the folder on stdout. When the exit code isn't `0`, it reports the error, and doesn't
treat `latest` as a fresh build. `latest` is still the last good build, and its
`build.json` says which revision that is.

`status.json` is written only once the output folder has passed its checks. A run that
stops before then writes nothing at all, so `status.json` still holds the run before it:

- `-out` is not an absolute path (the command makes a relative one absolute itself),
- the checkout can't be found, for example a `-repo` outside any git repo, or
- the output folder is inside the checkout.

Every later failure, including an unknown `-arch`, a failed fetch, and a failed build,
writes `"ok": false`. So the exit code, not `status.json`, is the reliable signal.

A rebuild of a revision that already has a folder replaces that folder after the new
build passes its checks. If that final move fails, the earlier folder is put back, so
`latest` never points at nothing.

## Reproduce the checks

The tests in `internal/macbuild` run the whole pipeline against a throwaway git repo
with a small `cmd/game`. They need `git` and `go`, and no network:

```sh
go test ./internal/macbuild -v
```

| Test | What it proves |
|---|---|
| `TestBuildsDarwinArm64AndAmd64AndVerifiesArchitecture` | Both architectures build, pass the Mach-O check, fail it for the other architecture, record the Go version, and build the same bytes twice |
| `TestBuildsOneSelectedArchitecture` | `-arch amd64` builds only that binary |
| `TestRejectsUnknownArchitecture` | `-arch 386` is refused, `status.json` turns to `"ok": false`, and `latest` stays |
| `TestRejectsARelativeOutputFolder`, `TestVerifyRejectsAFileThatIsNotMachO` | Bad input is refused |
| `TestWritesNoStatusWhenTheCheckoutIsNotFound` | A run outside any repo writes nothing to the output folder |
| `TestRecordsTheFetchedMainRevision` | The build uses the fetched `origin/main`, not the checkout's `HEAD` or its uncommitted edits, and `build.json`, `latest`, and `status.json` name it |
| `TestRefusesAnOutputFolderInsideTheCheckout`, `TestRefusesAnOutputFolderInsideTheMainCheckoutOfAWorktree` | Output never lands in the source |
| `TestFailedBuildReportsClearlyAndKeepsTheLastGoodBuild` | A broken commit fails with its step, revision, and compiler error, and `latest` stays on the last good build |
| `TestFailedFetchReportsClearly` | A failed fetch fails without publishing |
| `TestReplacesAnEarlierBuildOfTheSameRevision` | A rebuild leaves no stale files |
| `TestFailedPublishRestoresTheEarlierBuild` | A rebuild whose final move fails puts the earlier build back under `latest` |

To check a real build by hand:

```sh
dir=$(go run ./cmd/macbuild) && file "$dir"/game-darwin-*   # Mach-O 64-bit arm64 / x86_64
jq . "$dir/build.json"
git rev-parse origin/main                                    # equals "revision"
```

On the Mac, `lipo -archs game-darwin-arm64` prints `arm64` and
`codesign -v game-darwin-arm64` passes.

## Lic Pro Controller on the Mac (#232, retest for #91)

The `arcane_play` build reads the Bluetooth `Lic Pro Controller` natively through
a nonexclusive IOHID report reader (`internal/licpad`, Darwin only, using purego
so the build stays cgo-free). Keyboard and standard gamepads keep working at the
same time. Left stick moves, the bottom face button jumps and confirms, the right
face button cancels, and minus opens the menu. Labels are not final.

Set `ARCANE_PAD_DEBUG=1` to print `FOCUS`, `DISCOVER`, `RAW`, `SOURCE`, `STATE` and `ROUTE`
lines to standard error. They are off by default.

Retest on the Mac, writing down what you see for each step:

1. Cold start: connect the pad first, then launch `ARCANE_EXPEDITION=pump arcane_play`. Input stays off
   until the window is focused and the controls are neutral.
2. Focus recovery: connect the pad while another app has focus, click the game,
   release everything, then move and jump on the same connection.
3. Keyboard: play with the keyboard, then with both devices at once.
4. Menu: minus opens it, stick moves, bottom confirms, right cancels, and no jump
   or room switch leaks back into play.
5. Focused disconnect: hold right, switch the pad off, and note the seconds until
   the character stops.
6. Reconnect: switch the pad on again, wait for neutral, and check there is no drift.
