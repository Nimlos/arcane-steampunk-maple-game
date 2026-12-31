# Hunting grounds · Set 2

**31 December 2026 · Ten approved paintings · Ten walkable assemblies**

Open [the private desk](../art-previews.md#browse-world-art) at
`/#world/hunts-2` and choose a card. The pixel view opens at the same
stop as the painting. Step through its neighbours with the arrows.
Choose **Walk the route** for manual controls or a **Guided walk** out
and back. **Scene viewer** shows the individual layers. **Set 2 first
landmarks** keeps the [first drawing](../../art/plans/set-2.md) for each.

[The old waterline](../old-waterline/brief.md) is the owner-approved
five-screen reference in revision 01. Its layout revision 03 and
the other nine layout revisions 04 are ready for review.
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
space to turn around. The [connected game](playable.md) follows these links. The isolated
practice starts below retain their temporary passage.

## Play in the game

Run `make hunt` for Old Waterline. To start elsewhere, use one of the
commands below. In the browser, choose **Game playtest** on any Set 2
card, save the HTML file and open it locally. Press **H** and select a
hunting ground to begin a fresh [connected run](playable.md). The same
file includes both sets.

For isolated practice with `make hunt`, walk with the arrows and jump
with Space. At the left entrance, press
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

## Layout review · 31 December 2026

Try Snow Line first. Run into the rise at the third screen, jump onto
the snow from a standstill, then climb one lookout and return via the
other. The 192 px break is too wide for a level jump. Use the snow
below to switch sides. Compare this with the longer runs on Cooled
Flows and Floating Stones. Can you tell where to drop and how to get
back up without the ledge overlay?

| Ground | What changed or stayed | Jumps out / back on the high route |
| --- | --- | ---: |
| Silver Saddles | The last rise over the skiff is now 32 px. Keep the turf open for the return. | 7 / 6 |
| Shipyard Shelves | Three 48 px steps lead onto the gantries. Descend from the cove crest towards the beacon. | 9 / 9 |
| Floating Stones | The third screen rises 32 px. Three grass pieces make one 416 px lookout at x1936–2352. Drop at either end. | 10 / 9 |
| Drifting Orchard | Start with a 48 px hop. Two lower crests frame the splash with a 16 px dip between them. | 6 / 6 |
| Snow Line | The central perch moves out of the gap. A 16 px snow step gives both lookouts a 64 px approach. | 9 / 9 |
| Flood Line | Four easier approaches flank the long crossing. Turn at the 288 px inspection deck or continue to the twin mesas. | 14 / 12 |
| Old Waterline | Lower the x2320 peak one tile. Keep the three central stages and the open shoal. | 9 / 9 |
| Cooled Flows | Jump onto a 32 px basalt step. Four caps form a 512 px return deck at x2240–2752 with no midspan drop. | 11 / 8 |
| Storm Crowns | Keep the two overlapping limbs and the 288 px recovery at each end. Lower the late lookout one tile. | 8 / 7 |
| Drying Canopy | Keep the sea-side step back to the mirror. Lower the high root beyond the fog. | 9 / 8 |

These counts come from `TestHuntGeometry` in the game simulation. It
holds direction and jumps roughly 48 px before the next level or higher
landing. It requires the full width of the body to land on each piece
both ways. Counts describe one path through all the pieces. The lower
route needs one jump each way in the three grounds with raised terrain
and none in the other seven. The tests also check that the player can
jump from a stop against either face of a rise.

### Missed jumps

In a separate simulation, approach a bank from 98 px away. Hold
direction for 20 ticks at 2.5 px per tick before jumping. Repeat with
14 and 26 ticks. For each timing, also try releasing or reversing
direction after 12 airborne ticks. On landing, resume the approach
and jump again if stopped against the step. All 54 trials across six
approaches reached solid ground on top.

From x1232 on Snow Line, holding right lands at x1329.5 on the snow
after 39 ticks. Six ticks earlier, the shelf catches the edge of the
body at x1287 after 28 ticks. Keep walking for 19 more ticks to reach
the snow. This catch happens on both sides of Snow Line and on the
west approach to Floating Stones. At Cooled Flows, releasing or
reversing early can return the player to the lower floor for a retry.
Controller feel and combat spacing remain open.

The highest tops moved from y112 to y128 to keep the Traveller in
frame at the peak of a jump. Only the positions of 65 existing layers
changed. The source drawings, scale, stacking order and motion stay
the same. Use the [route records](hunts.json) for the latest dimensions.
Earlier briefs describe the original proposals.

## Walkable assemblies

The earlier platform pass added 100 one-way landings, bringing the total from
42 to 142 across 53 screens. Every screen has a raised path. All ten
grounds retain a lower route. The [route records](hunts.json)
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
After refreshing the [world graph](playable.md#replace-a-placeholder),
add `--install` to the final command to regenerate the committed game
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
