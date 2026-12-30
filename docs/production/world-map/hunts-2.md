# Hunting grounds · Set 2

**30 December 2026 · Ten approved paintings · Ten walkable assemblies**

Open [the private desk](../art-previews.md#browse-world-art) at
`/#world/hunts-2` and choose a card. The pixel view opens at the same
stop as the painting. Step through its neighbours with the arrows.
Choose **Walk the route** for manual controls or a **Guided walk** out
and back. **Scene viewer** shows the individual layers. **Set 2 first
landmarks** keeps the [first drawing](../../art/plans/set-2.md) for each.

[The old waterline](../old-waterline/brief.md) is the owner-approved
five-screen reference. The other nine are ready for environment review.
Leave population until routes and the monster library are ready. Defer
sound until the regional themes and their local variations are planned.
The [first set](hunts.md) remains at `/#world/hunts-1`.

## Why these places

The [regional hunting study](levels.js) names a local hunt in each
landscape and suggests a range for the region. This set explores one
ordinary ground in each of the ten remaining mainland regions. Each
ground uses part of that range. The five highest use the first bands
from the regional examples. Keep hunter recommendations separate from
enemy levels and ranks. The Reef shallows have their own crossing and
an unsited ferry landing.

All ten pins suggest local excursions from existing settlement sites.
Follow the dashed line back to the same settlement. The far end gives
space to turn around. The [settlement routes](journeys.md) and game
exits stay unchanged.

## Walkable assemblies

The nine routes in motion review 02 cover 48 screens with 39 one-way
platforms. They use 105 distinct drawings in 1,114 placements, of which
506 move or change appearance. This pass introduces 8 new or adapted
sources and draws 97 from earlier work. The existing meadow now lets
the drifting islands cast their own shadows. The initial assemblies used
98 drawings in 1,079 placements.

Choose **Replay motion** to return to the painting’s camera stop at time
zero. For example, watch the orange land at 2.4 seconds or hold the
camera still for a 16-second island drift. Each row counts a shared
drawing once for that route. New counts sources from this motion pass.
The last column numbers the painting’s stop from 1.

| Assembly | Region | Screens | Platforms | Drawings | New | Placements | Animated | Painting |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [The silver saddles](../../art/scenes/silver-saddles/README.md) | N13 | 4 | 3 | 19 | 2 | 102 | 46 | 1 |
| [Shelves above the shipyards](../../art/scenes/shipyard-shelves/README.md) | N03 | 5 | 6 | 25 | 2 | 120 | 79 | 1 |
| [Grass under the floating stones](../../art/scenes/floating-stones/README.md) | N07 | 6 | 6 | 19 | 1 | 128 | 84 | 1 |
| [The drifting orchard](../../art/scenes/floating-orchards/README.md) | N12 | 4 | 3 | 26 | 0 | 127 | 45 | 2 |
| [The moving snow line](../../art/scenes/snow-line/README.md) | N04 | 5 | 2 | 18 | 2 | 128 | 56 | 2 |
| [The green flood line](../../art/scenes/flood-line/README.md) | N06 | 7 | 3 | 16 | 2 | 128 | 52 | 1 |
| [The cooled flows](../../art/scenes/cooled-flows/README.md) | N14 | 6 | 11 | 19 | 1 | 128 | 42 | 1 |
| [Storm-bent crowns](../../art/scenes/storm-crowns/README.md) | N05 | 6 | 3 | 16 | 1 | 126 | 71 | 1 |
| [The drying canopy](../../art/scenes/drying-canopy/README.md) | N11 | 5 | 2 | 20 | 0 | 127 | 31 | 3 |

The [route records](hunts.json) give the current 16 px collision grid.
Every ground has a continuous, level recovery path. The silver saddles
suggest the rise with grass instead of a slope. At the drying canopy,
climb from the left to reach the mirror at y160. On the way home, walk
under it and double back via the low root. At the cooled flows, try all
eleven landings and return below. In the canyons, look for the single
mesa on the way out and the pair on the return.

## Reproduce the review

From the worktree root, export the walks for a browser and the isolated
rooms for native simulation. Use an empty directory outside the checkout.
The game route and its exits stay unchanged.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/hunts.py --walk "$out" silver-saddles shipyard-shelves floating-stones floating-orchards snow-line flood-line cooled-flows storm-crowns drying-canopy
"$main/.venv/bin/python" tools/art/export_hunts.py --out "$out/native"
```

## Estimates for the painted views

These earlier estimates cover the painted view only. They count repeats
and animation frames once, and include proposed pieces that the current
build combines, substitutes or leaves open. Use the assemblies above for
the actual source count and placements across the full route.

| Ground and brief | Region | Hunter levels | Screens | Reuse | Adapt | New | Total |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| [C1 · The silver saddles](../silver-saddles/brief.md) | N13 | 12–18 | 4 | 1 | 4 | 19 | 24 |
| [I1 · Shelves above the shipyards](../shipyard-shelves/brief.md) | N03 | 16–24 | 5 | 3 | 6 | 18 | 27 |
| [U1 · Grass under the floating stones](../floating-stones/brief.md) | N07 | 22–35 | 6 | 4 | 3 | 17 | 24 |
| [W1 · The drifting orchard](../floating-orchards/brief.md) | N12 | 35–48 | 4 | 3 | 5 | 16 | 24 |
| [T1 · The moving snow line](../snow-line/brief.md) | N04 | 42–60 | 5 | 1 | 6 | 16 | 23 |
| [O1 · The green flood line](../flood-line/brief.md) | N06 | 65–95 | 7 | 1 | 4 | 15 | 20 |
| [L1 · The old waterline](../old-waterline/brief.md) | N10 | 75–105 | 5 | 5 | 4 | 14 | 23 |
| [B1 · The cooled flows](../cooled-flows/brief.md) | N14 | 80–110 | 6 | 4 | 4 | 22 | 30 |
| [G1 · Storm-bent crowns](../storm-crowns/brief.md) | N05 | 130–155 | 6 | 0 | 4 | 17 | 21 |
| [P1 · The drying canopy](../drying-canopy/brief.md) | N11 | 140–165 | 5 | 4 | 5 | 14 | 23 |
| **Across studies** | | | **53** | **26** | **45** | **168** | **239** |

## Read the evidence

At 640 × 360 the scale figure stands 48 px high. The original briefs
record the pitches and proposed dimensions. The assembly notes and walk
files identify the current geometry and the question for each review.
Record any approval against its precise revision in the shared brief.
The [production workflow](../README.md#from-concept-to-walkable-preview)
covers the art passes, route assembly and separate roster review.
