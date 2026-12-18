# Approved scene verification

18 December 2026 · Proposed decision · Offline pilot for [#243](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/243)

## Context

Glasswater rounds 10–14 used the same scene revision. Round 13 passed
review and stopped when verification could not reconcile coverage. Round 14
stopped on incompatible descriptions of the willow's position. See the
[current review contract](compositor-review.md). That contract remains in
force for #172, including independent review and verification. Keep #163
before #146 and preserve #147.

## Decision proposed

Art Studio owns the ordered composition and preview. The owner approves one
identified revision in motion before programming. Consume the approved
scene directly or export it mechanically. Compare deliveries against the
studio revision and show focused differences. Retain independent technical
review and integrated game tests. Keep aesthetic decisions with the owner.

A PNG and layout inventory misses Lua timing changes. Manual sampling can
miss a single bad frame. Two exhaustive image reviews repeat expensive work
on identical evidence. Exact comparison covers every **scheduled** view,
including all registered sheet variants. It cannot cover all combinations
of independent animation phases. Add explicit interaction cases to the
trusted schedule when needed.

## Offline qualification

Run from the root of a clean studio checkout in the existing offline gallery
sandbox with the art environment, Playwright and PIXELAITE_PX configured.
In a linked worktree use the main checkout's virtual environment and px.lua.
Use an empty output location outside the repo. Never run candidate Python,
Lua or HTML in the trusted checkout.

```sh
python tools/art/scene_reference.py glasswater-station \
  docs/production/glasswater/review/approved-layout.json 93fc812 \
  "$TMPDIR/studio-glass" \
  --dependency docs/production/glasswater/review/glasswater-172-waterline.html
```

The revision identifies the studio delivery. Supply any extra project files
with repeated `--dependency`. The exporter pins the ordered layout, images,
animation sources, shared Lua modules, resolved clip widths, offsets, timing,
ground profile, applicable HUD and map inputs, renderer sources, px.lua,
Pillow, Chromium version and image identities. It checks the player against
independent integer poses at scheduled positions and immediately around
transition, wrap and travel boundaries. The profile enforces configured
anchors and contacts. It creates a new directory and writes reference.json
last. Discard incomplete exports. Keep approved PNGs for visual differences.

The printed digest identifies a **proposed** reference. An owner decision
must bind the delivery revision, preview and digest outside the candidate.
The pilot takes the digest explicitly. Never read a replacement pin from the
job, automatically bless an export or infer approval from a matching render.
Until production support exists, keep the current admission checks and gates.

Run the comparison using trusted tools against immutable, staged data.
LAYOUT is relative to the candidate root. GALLERY is the retained gallery.out
directory from that same candidate. DIFF must be a new path outside both trees.

```sh
python tools/art/scene_proof.py "$TMPDIR/studio-glass" "$TRUSTED_SHA256" \
  docs/art/scenes/glasswater-station/scene.json "$GALLERY" \
  --root "$CANDIDATE" --diff "$DIFF"
```

The checker derives every required filename and grid cell from the pinned
schedule. Every artifact is rehashed before a match. Equal encoded bytes
reuse the reference decode. Different encodings require equal decoded RGBA.
A colour-only difference counts even when alpha is unchanged. For a pixel
difference, inspect the first affected file, bounding box, nearby filenames,
expected and actual crops and difference mask. The verifier never writes job
status or triggers another worker.

| Exit | Meaning | Next action |
|---|---|---|
| 0 MATCH | Equivalent scheduled evidence | Continue independent technical and integration checks. |
| 2 INTAKE | Wrong pin, changed delivery file or tool drift | Resolve provenance or restore the pinned inputs. |
| 3 DIFFERENCE | Layout, clip or decoded image differs | Reproduce using the same renderer before assigning a scene fix. Send intentional changes to Art Studio. |
| 4 EVIDENCE | Missing, malformed or corrupt artifacts | Repair capture or inspection tooling. Rerun comparison on intact evidence. |

A nonzero exit never confers approval. No mutable PASS cache is used.
After interruption, repeat only the comparison against the same immutable
export and captures. The exporter and browser need not run again. Missing
artifacts require a new capture. Preserve both old and new records.

## Measurements

On the Linux development host, the first canvas of the archived Glasswater
preview with tank and waterline enabled independently reproduced the complete
round 14 motion and sheet indexes. The regenerated studio reference matched
all five retained galleries from rounds 10–14. The old round 8 timeline was
rejected. The Meridian Gateway study exercised a different canvas, moving
layers and the explicit no-HUD profile. It is a portability fixture only.

| Case | Raw frames | Additional sheets | Pose samples | Approximate reference disk |
|---|---:|---:|---:|---:|
| Glasswater | 1,572 | 1,188 | 1,707 | 300 MiB |
| Meridian | 3,361 | 841 | 3,487 | 216 MiB |

Warm comparisons took about 0.2 s per gallery without model calls. This
excludes export, rendering, repository checks and independent review.
Storage is dominated by retained PNGs. The Glasswater manifest was about
508 KiB. No monetary saving has been measured.

Run `python -m unittest discover -s tools/art/tests -t tools/art -p test_scene_proof.py`
and the repository checks. The fixtures cover altered inputs and ordering,
wrap and timing errors, one changed pixel, lossless re-encoding, broken
coverage, interruption, recovery and invalidation.

## Before live use

1. Bind the approved digest to a trusted Art Studio delivery and its reviewed
   revision in the existing intake registry. Enforce that binding before
   programming and independently at verification. Verify source dependencies
   for each new profile. The pilot conservatively pins the shared Lua tree.
2. Record the candidate capture environment, including Chromium, alongside
   the trusted judge evidence. Legacy indexes lack browser identity. Treat
   unexplained environment drift as a tooling hold. Use controlled comparison
   and explicit approval to rebaseline.
3. Have QA challenge negative fixtures independently. Present results for
   owner approval before changing either role, the coordinator or admission.
   Keep the existing path for unsupported profiles. Verify moving patrols,
   live HUD clipping and controls in game. Offline pixel comparisons apply
   only within the same renderer.
4. For a future opt-in path, bind recovery to current head, patch, base,
   policy, fixture, tool and evidence identities. Recheck all guards. Resume
   the failed stage only. Permit at most one retry for a transient tooling
   failure. Never share role opinions. Disable the path on any missed defect,
   stale reuse or unexplained drift and return to existing checks.
