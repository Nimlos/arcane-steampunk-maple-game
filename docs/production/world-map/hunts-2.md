# Hunting grounds · Set 2

**30 December 2026 · Ten approved paintings · Ten walkable assemblies**

Open [the private desk](../art-previews.md#browse-world-art) at
`/#world/hunts-2` and choose a card. The pixel view opens at the same
stop as the painting. Step through its neighbours with the arrows.
Choose **Walk the route** for manual controls or a **Guided walk** out
and back. **Scene viewer** shows the individual layers. **Set 2 first
landmarks** keeps the [first drawing](../../art/plans/set-2.md) for each.

[The old waterline](../old-waterline/brief.md) is the owner-approved
five-screen reference in revision 01. Its platform revision 02 and
the other nine platform revisions 03 are ready for review.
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
space to turn around. The [settlement routes](journeys.md) and default
expedition stay unchanged.

## Play in the game

Run `make hunt` for Old Waterline. To start elsewhere, use one of the
commands below. In the browser, choose **Game playtest** on any Set 2
card, save the HTML file and open it locally. Press **H** and select a
hunting ground to begin a fresh run. The same file includes all ten.

Walk with the arrows and jump with Space. At the left entrance, press
Up to reach Glasswater Landing. The middle entrance on the pier leads
back. The far end of each ground is a turnaround. Hold R to restart.
The temporary passage appears only in the selected playtest. The world
map uses the planned site while the regional chart shows the passage.
Monsters and sound are deferred in these rooms.

| Game label | Launch command |
| --- | --- |
| Silver Saddles | `make hunt HUNT=silver-saddles` |
| Shipyard Shelves | `make hunt HUNT=shipyard-shelves` |
| Floating Stones | `make hunt HUNT=floating-stones` |
| Drifting Orchard | `make hunt HUNT=floating-orchards` |
| Snow Line | `make hunt HUNT=snow-line` |
| Flood Line | `make hunt HUNT=flood-line` |
| Old Waterline | `make hunt HUNT=old-waterline` |
| Cooled Flows | `make hunt HUNT=cooled-flows` |
| Storm Crowns | `make hunt HUNT=storm-crowns` |
| Drying Canopy | `make hunt HUNT=drying-canopy` |

## Walkable assemblies

The platform pass adds 100 one-way landings, bringing the total from
42 to 142 across 53 screens. Every screen has a raised path. All ten
grounds retain a continuous lower route. The [route records](hunts.json)
define the tops on a 16 px grid. The native simulation visits each
landing in both directions. Choose **Ledges** to highlight the tops,
or **Replay motion** to return to the painting’s camera stop.

The scenes share 118 distinct drawings in 1,333 placements. Three new
platforms supply the [timber gantry](../../art/studies/shipyard-shelves-gantry/),
[grassy rock](../../art/studies/floating-stones-shelf/) and
[sandstone shelf](../../art/studies/flood-line-shelf/). Each row counts
a shared source once for that ground. The last column numbers the
painting’s stop from 1.

| Assembly | Region | Screens | Previous tops | Current tops | Drawings | Placements | Animated | Painting |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [The silver saddles](../../art/scenes/silver-saddles/README.md) | N13 | 4 | 3 | 11 | 21 | 110 | 46 | 1 |
| [Shelves above the shipyards](../../art/scenes/shipyard-shelves/README.md) | N03 | 5 | 6 | 14 | 26 | 128 | 79 | 1 |
| [Grass under the floating stones](../../art/scenes/floating-stones/README.md) | N07 | 6 | 6 | 17 | 20 | 139 | 84 | 1 |
| [The drifting orchard](../../art/scenes/floating-orchards/README.md) | N12 | 4 | 3 | 11 | 27 | 135 | 45 | 2 |
| [The moving snow line](../../art/scenes/snow-line/README.md) | N04 | 5 | 2 | 14 | 18 | 140 | 56 | 2 |
| [The green flood line](../../art/scenes/flood-line/README.md) | N06 | 7 | 3 | 19 | 18 | 144 | 52 | 1 |
| [The old waterline](../../art/scenes/old-waterline/README.md) | N10 | 5 | 3 | 13 | 29 | 129 | 22 | 1 |
| [The cooled flows](../../art/scenes/cooled-flows/README.md) | N14 | 6 | 11 | 17 | 19 | 134 | 42 | 1 |
| [Storm-bent crowns](../../art/scenes/storm-crowns/README.md) | N05 | 6 | 3 | 13 | 16 | 136 | 71 | 1 |
| [The drying canopy](../../art/scenes/drying-canopy/README.md) | N11 | 5 | 2 | 13 | 20 | 138 | 31 | 3 |

Try the two approaches to the mirror on The drying canopy. The low
root on the sea side makes the return climb possible. On The old
waterline compare the broken piers by the sail with the higher deck
above the beacon. On The cooled flows, try all 17 shelves on the way
out and follow the salt line home.

## Reproduce the review

From the worktree root, export the walks for a browser and the isolated
rooms for native simulation. Use an empty directory outside the checkout.
Add `--install` to the final command to regenerate the committed game
rooms, scene layers and embedded art list after the simulation passes.
The temporary passage is attached when the selected game starts.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/hunts.py --walk "$out" silver-saddles shipyard-shelves floating-stones floating-orchards snow-line flood-line old-waterline cooled-flows storm-crowns drying-canopy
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
