# Approved scene verification

18 December 2026 · Proposed decision · Unreleased pilot for [#243](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/243)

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
Keep the existing gates for every delivery without an approved registration.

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

## Factory integration in the pilot

The draft branch adds one optional `scene_proof` object to a trusted
`art_deliveries` entry. **No production delivery is enrolled.** The following
illustrates the shape only. Keep the decision, artwork, layout, preview and
manifest under review before registration. Store the large reference PNGs
outside Git for use by the offline difference tool.

```json
{
  "approval": "Owner decision and immutable studio revision",
  "files": {
    "docs/production/example/layout.json": "<approved SHA-256>",
    "docs/production/example/preview.html": "<approved SHA-256>",
    "docs/production/example/reference.json": "<approved SHA-256>"
  },
  "scene_proof": {
    "slug": "example",
    "revision": "<studio revision>",
    "layout": "docs/production/example/layout.json",
    "preview": "docs/production/example/preview.html",
    "manifest": "docs/production/example/reference.json"
  }
}
```

- Register the ground profile first. A card cannot select a reference path
  or enable this mode through its instructions. Art intake rechecks the
  trusted files, manifest dependencies, base and candidate checkout.
- For a registered implementation, the coordinator copies the exact pinned
  JSON to the designated scene path in the disposable workspace. The brief
  supplies the slug, target and image inventory. The compositor validates
  the staged layout. Changes to its bytes block delivery. No studio file
  path or layer values need to be transcribed into the brief.
- Only a compositor card consuming a registered delivery uses the new
  comparison. Its trusted gallery runs with `--attest-scene` inside the
  checks sandbox. It records browser version, renderer and fixture identity,
  clips, ordered layout, PNG hashes and decoded RGBA hashes. The gallery
  report binds the additional evidence to the same capture. Old captures
  without these fields qualify for offline research only.
- The coordinator rehashes the original frames and sheets and validates the
  evidence against the manifest. A proof mismatch, incomplete capture or
  intake problem stops the attempt before image inspection or a new
  implementation. Inspect the attached report for the cause. The offline
  comparison can produce a crop from the retained reference images.
- A match still requires two independent technical verdicts on the gated
  revision. Each role receives the technical brief, patch, candidate data
  and evidence summary without image attachments or the other role's
  report. A PASS requires the exact manifest SHA-256, frame count and
  findings on separate labelled lines. The coordinator checks the fields
  again before granting or restoring credit. An unrelated number in prose
  cannot establish the count. Target and scope checks
  still apply. The model calls are text-only. Unregistered cards keep their
  existing independent visual inspection procedure.
- The coordinator records the review digest after approval and guard checks.
  A resumed or explicitly authorised review-only attempt repeats the gate,
  capture and comparison. It reuses that role's PASS only when the prior
  report, head, base, patch, issue, handoff, evidence, approval, role policy
  and tooling inputs still match. No review receipt can stand in for
  verification. A damaged receipt forces a fresh review. A failed capture
  can only be retried against the independently pinned reference, on the same
  candidate, using the existing explicit review-only recovery. This also
  applies if the previous motion summary is absent and the coordinator
  recorded an EVIDENCE hold. Both roles must then run again. A changed
  motion digest from an intact capture still stops recovery. No automatic
  extra implementation or paid retry is scheduled by the comparison.

## Qualification and release

The trusted gallery captured both scenes in the factory sandbox in separate
fixture directories. It matched 2,760 Glasswater images and 4,202 Meridian
images including sheet variants. A stale layout, Lua-only and PNG-only
changes, damaged raw frame and changed browser identity all blocked the
comparison. Restoring the raw frame restored the match. Automated recovery
tests used isolated fake workers, reviews and publication. They exercised
an interrupted verifier, independent verdicts, a failed capture, changed
base, input drift, altered reports and invalid receipts.

Run the repository checks, including `test_scene_delivery.py`, the compositor
role tests in `test_artist.py` and the real gallery tests. Before rollout,
obtain an independent QA review of the proposed controls and run a separately
authorised supervised trial of the technical roles. No paid candidate review
was part of this qualification. Record the owner's decision before enrolling
any delivery. Do not enrol #172 retroactively.

To roll back, remove the opt-in from the trusted delivery in a reviewed
change, retaining the pinned art files and decision. The old gate remains
available. Investigate any missed defect or unexplained environment drift
before resuming use. Test moving actors, live HUD and controls separately
in the game.
