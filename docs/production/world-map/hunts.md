# Hunting grounds · Set 1

**Environment review 01 · 30 December 2026 · Awaiting owner review.**
Open **Hunt concepts** on the [private desk](../art-previews.md#browse-world-art)
at `/#world/hunts-1`. See [Set 2](hunts-2.md) for the other mainland regions.
Follow one card into its study. Each ground has a
separate decision. Choose the place where you would most like to spend
another ten minutes hunting. The first test is whether the landmark
helps you find a friend or turn back without a guide.

Start with **A sheltered clearing**. The spray stops at the root and a
single low perch overlooks the hunt. Compare it with the open chase in
**Grass above the spray**. For a first visit to the delta, compare
**Kite Weir** with **Lantern Fen**. One gives a solo player a lookout.
The other gives two friends a pool each.

## What connects

- Keep [both forest crossings](../waterfall-forest/brief.md#two-independent-crossings).
  Water clocks leads to H1, the mist crossing and H2 on one side,
  H4, the exposed ledge and [H3](../fern-pools/brief.md) on the other.
  Both reach Moss nurseries. H5 leads away from the nursery towards the
  optional recess. H3 already has its own study and development playtest.
- Try the four overlapping [Reed delta bands](../reed-delta/README.md#grounds-in-design).
  Keep Glasswater Landing safe. R1 forks to R2 and R3. They rejoin at
  R4 on the way to Reed weaving. These links are proposals.
- The [regional hunting study](levels.md) suggests Kelp beds near
  Kelp gardens and The violet grove near Moth watching. Try each from
  its nearby town. Leave the far crossing open.

## Art estimates

These are first estimates for the illustrated view and named approach
pieces in each brief. Counts include the same reused source again if
another ground needs it. Animation frames and repeated placements count
once within a study. Complete routes will need further pieces. Reconcile
the inventory against approved references before commissioning assets.

| Study and brief | Hunter levels | Screens | Reuse | Adapt | New | Total |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| [H1 · An easy riverbank](../alder-bank/brief.md) | 8–12 | 4 | 15 | 2 | 16 | 33 |
| [H2 · A sheltered clearing](../root-clearing/brief.md) | 6–12 | 3 | 10 | 6 | 12 | 28 |
| [H4 · A braided stream](../braided-stream/brief.md) | 12–17 | 5 | 12 | 4 | 7 | 23 |
| [H5 · Grass above the spray](../silver-grass/brief.md) | 17–24 | 6 | 4 | 4 | 10 | 18 |
| [R1 · Bobbin Bank](../bobbin-bank/brief.md) | 1–3 | 4 | 4 | 5 | 15 | 24 |
| [R2 · Kite Weir](../kite-weir/brief.md) | 3–6 | 5 | 6 | 5 | 17 | 28 |
| [R3 · Lantern Fen](../lantern-fen/brief.md) | 5–9 | 4 | 2 | 6 | 17 | 25 |
| [R4 · Loom Reach](../loom-reach/brief.md) | 8–12 | 6 | 1 | 4 | 21 | 26 |
| [K1 · Kelp beds](../kelp-beds/brief.md) | 5–9 | 5 | 0 | 4 | 19 | 23 |
| [V1 · The violet grove](../violet-grove/brief.md) | 10–16 | 5 | 3 | 5 | 17 | 25 |
| **Across studies** | | **47** | **57** | **45** | **151** | **253** |

## What the sketch tests

**Concept** shows a single painting at gameplay scale. Move the Traveller
to compare the height of a shelf or check a sightline. **Try route** is a
flat platform sketch that reads the Traveller clips and player tuning.
Run, jump, miss a shelf and walk home. Use the guided walk to check the
length and climbs. The ground stays continuous beneath the shelves.
The clearing and grove perches use a 64 px rise. The meadow and loom have
extra steps to reach the high timber. The sketches omit slopes, gates,
hazards, combat, scenery joins and audio playback. Exit intent and
listening checks are in each brief.

On approval, record the exact revision and scope in the area brief.
Use the [hunting ground workflow](../README.md#from-concept-to-walkable-preview)
for pixel work, an assembled route and a separate roster review.
Hunter ranges, enemy levels and ranks, permanent exits and commissions
remain open. No gameplay data changes with these proposals.

## Refresh a study

The [study registry](hunts.json) feeds the private map. Keep each location
ID stable. Forest pins and trails come from [Plan B](forest.js). Other
pins are provisional continent coordinates. List each proposed trail
once under `to`. Each stop spans 640 px. Each ledge gives its left edge,
right edge and top in route pixels. The feet coordinates position the
scale figure in the painting.

From a trusted worktree, use the main checkout’s environment. Omit the
slug from the first Python command to export every study. Review the
standalone HTML before publishing it. Use the exact review question
from the brief for each publication.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/hunts.py "$out" root-clearing
tools/art/review publish root-clearing-concept "$out/root-clearing.html" \
  --cover docs/production/root-clearing/concept-01.png --stage owner \
  --title "A sheltered clearing · N08 H2" --artist "Art Studio" \
  --kind "Hunting ground concept" \
  --ask "After escaping D1, would you stop on the perch to choose a target or keep running to town?"
tools/art/review world
```
