# Combined Mac playtest candidate

[Card #323](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/323)
uses the same executable for the [Caelbridge expedition](../caelbridge-expedition/playtest.md)
and the [pumping station](../../box-playtest.md). The [Mac builder](../../macos-build.md)
fetches `origin/main`. The commit in `build.json` identifies the game under test.
The checkout running the verifier can contain newer tests and documentation.

## Verified 29 December 2026

The builder selected `bd5344d9617fa3bdd881140272900b651dd846b8` from merged
main after #321 and #322. Both targets reproduced byte for byte. All 32 files
listed in the local evidence manifest passed checksum verification.

- Build folder `~/.cache/arcanesteampunk/playtest-323/bd5344d9617fa3bdd881140272900b651dd846b8/`
- Evidence folder `~/.cache/arcanesteampunk/playtest-323/evidence-bd5344d9617fa3bdd881140272900b651dd846b8/`

| File | SHA-256 |
| --- | --- |
| game-darwin-arm64 | `2a3ed18d8893d815f4c438a8b92a22bccc85bb882965055d10d54c962585511b` |
| game-darwin-amd64 | `fb015b1f948c2a4acb080ae835505305615fd90e24b1e77a0c79d12cc2ce4d3b` |
| NOTICES.txt | `91e8c0a0620e740060dc3cc8daa7d4839416707f73cd0fe0eaf3b9da4fbc87b2` |
| SHA256SUMS | `49ac62fc8bf01f4a18a5577169b6f076532e42cdb09126d38e39ef0fdf21acc6` |

All eight regression groups, the full Go suite and the simulation dependency
check passed. The round trip visited all eight areas and returned by ferry.
Coverage included both skills, bindings, low MP, Journal focus, menus, ring and
attribute changes, pause, defeat, restart and simulated reconnect. Evasion,
Heavy Strike and Sweep passed in the pumping station along with the illustrated
and grey-box comparison. The Plaza and Reedbank loops and independent mute
checks passed. The [group definitions](../../../internal/candidate/regress.go)
list the tests.

All 21 captures matched at whole scales. The three folders contain
`hit.png` for the illustrated pumping station, `reedbank-attack.png` for
live combat, and `warning-100.png`, `warning-50.png` and `warning-0.png`
for the HUD study. The captures show the enemy health bar, HP and MP values
and attack prompts without clipping. All 696 opaque warning pixels stayed
identical across the three distinct effects frames.

On Linux amd64 with Go 1.27.5 and an Intel i7-13700K (24 logical CPUs),
the median of three runs gave the following CPU measurements. Full samples
are in the local `results.md`.

| Operation | Time per operation | Bytes allocated | Allocations |
| --- | ---: | ---: | ---: |
| Scene tick | 41.50 ns | 0 | 0 |
| CPU composition | 2.397 ms | 308315 | 19 |
| Placement at X 0 | 127.2 ns | 0 | 0 |
| Placement at X 304 | 98.10 ns | 0 | 0 |
| Placement at X 640 | 105.4 ns | 0 | 0 |

## Reproduce the checks

On the Linux desktop, from the repository root or a worktree, use the project's
Python environment with Pillow, Go, Git, tar and Xvfb. Run the build once.
To check an existing candidate, set `dir` to the recorded absolute folder
and skip the build. A fresh build can select a newer commit.

```sh
set -e
out="$HOME/.cache/arcanesteampunk/playtest-323"
dir=$(make macos MACBUILD_FLAGS="-out $out")
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
xvfb-run -a "$main/.venv/bin/python" tools/release/mac_playtest.py "$dir"
evidence="$(dirname "$dir")/evidence-$(basename "$dir")"
(cd "$evidence" && sha256sum --check SHA256SUMS)
```

1. `cmd/candidate` checks the folder name, full SHA, source ref, package,
   both Mach-O architectures, arm64 signature presence, SHA-256 sums and
   11 embedded files per binary. It rejects missing, extra or changed binaries.
2. The regression runner exports the recorded commit with the same Git archive
   routine as the builder. If the commit predates this verifier, the runner
   adds only the missing `candidate_test.go` files in `internal/menu` and
   `internal/combathud` to the temporary test copy. Every named test must pass.
   No test files enter the binaries.
3. The Python driver makes a separate clean export. It rebuilds both targets
   and compares every byte with the candidate. Use the same Go version for
   this comparison. It checks Liberation Serif and writes `NOTICES.txt` beside
   the binaries using the font copyright file, Go licence and the linked
   modules’ licence and notice files.
4. The capture host drives a Linux Ebitengine guest built from that clean
   export at 640×360, 1280×720 and 1920×1080. The output includes each input
   script and PNG. The driver compares every higher-resolution frame with the
   corresponding native pixels at integer scale. The key 8 study checks warning
   visibility at 100%, 50% and 0% player effects separately from live play.

Keep the revision folder and its sibling `evidence-<SHA>` together. A successful
run writes `results.md` and a final `SHA256SUMS` covering the report, scripts,
captures, build metadata, notices and both executables.

## Launch the recorded build

Copy the whole revision folder to the Mac. From that folder run either command.

```sh
case "$(uname -m)" in
  arm64) game=./game-darwin-arm64 ;;
  x86_64) game=./game-darwin-amd64 ;;
  *) exit 1 ;;
esac
chmod +x "$game"
"$game"                          # Caelbridge, starting at Central Station
ARCANE_EXPEDITION=pump "$game"   # Pumping station, V cycles views
```

## Owner checks still open

Record the build SHA, Mac and controller models, OS and findings on
[#88](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/88).

- [#91](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/91) covers
  physical launch, controller comfort, bindings and reconnect.
- [#115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115) covers
  menu focus, HUD and handheld readability. Check the two music loops and
  independent mute controls by ear. Record Switch results separately.
- [#147](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/147)
  compares both views at camera X 0, 304 and 640. Measure whole-frame times,
  percentiles and missed 16.67 ms frames during stationary play, crowded
  combat and menu transitions. CPU benchmarks cannot measure GPU or display time.
