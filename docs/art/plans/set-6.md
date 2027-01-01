# Hunting grounds · Set 6

The owner selected the [ten studio paintings](../../production/world-map/hunts-6.md)
on 1 January 2027 and approved all ten Walk 01 assemblies for integration.
The [connected routes](../../production/world-map/hunts-6.md#play-in-the-game)
use the same platforms and animation as the walks at `/#world/hunts-6`.
Monsters and audio are deferred.

## Environment inventory

The 48 views use **107 distinct drawings**. 14 are new Pixelaite
studies and 93 are existing drawings reused without changes. The assemblies
use 683 placements. 262 have a strip, motion keys or both.
Each strip counts once. The figures exclude the Traveller, interface and references.
Rows count unique sources per route, so shared assets contribute to more than one row.

| Ground | View | Screens | Tops | New | Reused | Placements | Moving | East / west jumps |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Tipping Tide](../scenes/tipping-tide/) | 2 | 4 | 9 | 1 | 23 | 70 | 27 | 7 / 8 |
| [Swallow Run](../scenes/swallow-run/) | 3 | 5 | 13 | 1 | 18 | 66 | 25 | 9 / 9 |
| [The Last Keel](../scenes/last-keel/) | 3 | 4 | 9 | 2 | 18 | 51 | 15 | 6 / 6 |
| [Uphill Rain](../scenes/uphill-rain/) | 3 | 4 | 9 | 1 | 22 | 71 | 30 | 7 / 7 |
| [Low Sky](../scenes/low-sky/) | 3 | 5 | 12 | 1 | 13 | 58 | 25 | 9 / 9 |
| [Supper Bend](../scenes/supper-bend/) | 3 | 4 | 8 | 2 | 23 | 92 | 41 | 6 / 6 |
| [The Blue Nave](../scenes/blue-nave/) | 4 | 6 | 14 | 3 | 7 | 60 | 19 | 11 / 12 |
| [One More Drop](../scenes/one-more-drop/) | 3 | 5 | 12 | 1 | 12 | 60 | 17 | 9 / 8 |
| [Button Strand](../scenes/button-strand/) | 3 | 5 | 13 | 1 | 22 | 80 | 28 | 9 / 9 |
| [Red Breath](../scenes/red-breath/) | 4 | 6 | 15 | 1 | 14 | 75 | 35 | 11 / 12 |

## Assembly decisions

- The shells and their pour, the two showers and their splashes, and the vent and its plume each use a 12-frame strip. The moving liquid stays registered to its source through the 2.4 second loop.
- The departing ferry has a separate drawing at its actual viewing size. The cabin, hull and trestles stay fixed as it recedes. Supper Bend uses a tiled rain strip behind the shelter with a 500 ms phase offset per tile.
- The glacier repeats at 13% parallax. The survey sled and the beam have independent placements. The light changes over 9.2 seconds. It can be moved without redrawing the vault.
- Platforms use the collision top at player depth. Moving a shelf leaves complete scenery behind it. The scene files give the world coordinates, scale, scroll ratios and motion keys for every placement.

## Route verification

- Walk 01 has 114 optional platforms over an uninterrupted return path. Each featured view starts with the Traveller centred. The guided round trip starts at the entrance.
- The automated runs used the current player tuning. The counts above use a 48 px takeoff. With a 42, 48 or 54 px lead, all landings supported the full width of the body going both ways. Walking off either lip of every platform recovered to the floor, sometimes via a lower shelf.
- The native loader exercised each exported scene and its empty route. The browser check sampled the camera every 80 px and 32 motion phases at each featured stop. No uncovered pixels were found. These checks cover unpopulated traversal. Encounters and controller feel await playtesting.

## Drawing sources

| Drawing | Treatment | Placements |
| --- | --- | ---: |
| [blue-nave-mark/mark.png](../studies/blue-nave-mark/mark.png) | New | 4 |
| [button-strand-mark/mark.png](../studies/button-strand-mark/mark.png) | New | 1 |
| [departing-koi-mark/mark.png](../studies/departing-koi-mark/mark.png) | New | 1 |
| [last-keel-mark/mark.png](../studies/last-keel-mark/mark.png) | New | 1 |
| [low-sky-mark/mark.png](../studies/low-sky-mark/mark.png) | New | 1 |
| [nave-light-mark/mark.png](../studies/nave-light-mark/mark.png) | New | 1 |
| [one-more-drop-mark/mark.png](../studies/one-more-drop-mark/mark.png) | New | 1 |
| [red-breath-mark/mark.png](../studies/red-breath-mark/mark.png) | New | 1 |
| [supper-bend-mark/mark.png](../studies/supper-bend-mark/mark.png) | New | 1 |
| [survey-sled-mark/mark.png](../studies/survey-sled-mark/mark.png) | New | 1 |
| [swallow-run-mark/mark.png](../studies/swallow-run-mark/mark.png) | New | 1 |
| [tipping-tide-mark/mark.png](../studies/tipping-tide-mark/mark.png) | New | 1 |
| [uphill-rain-mark/mark.png](../studies/uphill-rain-mark/mark.png) | New | 1 |
| [willow-shower-mark/mark.png](../studies/willow-shower-mark/mark.png) | New | 16 |
| [alder-bank-cork/cork.png](../studies/alder-bank-cork/cork.png) | Reuse | 2 |
| [cooled-flows-columns/columns.png](../studies/cooled-flows-columns/columns.png) | Reuse | 18 |
| [cooled-flows-ember/ember.png](../studies/cooled-flows-ember/ember.png) | Reuse | 6 |
| [cooled-flows-landing/landing.png](../studies/cooled-flows-landing/landing.png) | Reuse | 15 |
| [cooled-flows-spray/spray.png](../studies/cooled-flows-spray/spray.png) | Reuse | 4 |
| [cooled-flows-steam/steam.png](../studies/cooled-flows-steam/steam.png) | Reuse | 7 |
| [cooled-flows-wave/wave.png](../studies/cooled-flows-wave/wave.png) | Reuse | 4 |
| [dry-aqueduct-mark/mark.png](../studies/dry-aqueduct-mark/mark.png) | Reuse | 1 |
| [fern-pools/bank.png](../studies/fern-pools/bank.png) | Reuse | 8 |
| [fern-pools/crown.png](../studies/fern-pools/crown.png) | Reuse | 5 |
| [fern-pools/current.png](../studies/fern-pools/current.png) | Reuse | 2 |
| [fern-pools/drips.png](../studies/fern-pools/drips.png) | Reuse | 1 |
| [fern-pools/fern.png](../studies/fern-pools/fern.png) | Reuse | 8 |
| [fern-pools/foam.png](../studies/fern-pools/foam.png) | Reuse | 2 |
| [fern-pools/glitter.png](../studies/fern-pools/glitter.png) | Reuse | 8 |
| [fern-pools/grass.png](../studies/fern-pools/grass.png) | Reuse | 8 |
| [fern-pools/hanging.png](../studies/fern-pools/hanging.png) | Reuse | 8 |
| [fern-pools/lilac.png](../studies/fern-pools/lilac.png) | Reuse | 4 |
| [fern-pools/mist.png](../studies/fern-pools/mist.png) | Reuse | 13 |
| [fern-pools/ridge.png](../studies/fern-pools/ridge.png) | Reuse | 1 |
| [fern-pools/ring.png](../studies/fern-pools/ring.png) | Reuse | 21 |
| [fern-pools/shade.png](../studies/fern-pools/shade.png) | Reuse | 2 |
| [fern-pools/spray.png](../studies/fern-pools/spray.png) | Reuse | 12 |
| [fern-pools/trees.png](../studies/fern-pools/trees.png) | Reuse | 4 |
| [fern-pools/understory.png](../studies/fern-pools/understory.png) | Reuse | 4 |
| [fern-pools/wake.png](../studies/fern-pools/wake.png) | Reuse | 9 |
| [fern-route/ledge.png](../studies/fern-route/ledge.png) | Reuse | 18 |
| [fern-route/trunk.png](../studies/fern-route/trunk.png) | Reuse | 5 |
| [floating-orchards-lagoon/lagoon.png](../studies/floating-orchards-lagoon/lagoon.png) | Reuse | 1 |
| [floating-orchards-raft/raft.png](../studies/floating-orchards-raft/raft.png) | Reuse | 3 |
| [floating-stones-crest/crest.png](../studies/floating-stones-crest/crest.png) | Reuse | 6 |
| [floating-stones-lift/lift.png](../studies/floating-stones-lift/lift.png) | Reuse | 2 |
| [floating-stones-pasture/pasture.png](../studies/floating-stones-pasture/pasture.png) | Reuse | 3 |
| [floating-stones-shade/shade.png](../studies/floating-stones-shade/shade.png) | Reuse | 2 |
| [floating-stones-shelf/shelf.png](../studies/floating-stones-shelf/shelf.png) | Reuse | 35 |
| [floating-stones-slab/slab.png](../studies/floating-stones-slab/slab.png) | Reuse | 6 |
| [flood-line-belt/belt.png](../studies/flood-line-belt/belt.png) | Reuse | 4 |
| [flood-line-cistern/cistern.png](../studies/flood-line-cistern/cistern.png) | Reuse | 1 |
| [flood-line-dust/dust.png](../studies/flood-line-dust/dust.png) | Reuse | 5 |
| [flood-line-horn/horn.png](../studies/flood-line-horn/horn.png) | Reuse | 2 |
| [flood-line-mesa/mesa.png](../studies/flood-line-mesa/mesa.png) | Reuse | 16 |
| [flood-line-sand/sand.png](../studies/flood-line-sand/sand.png) | Reuse | 5 |
| [flood-line-shelf/shelf.png](../studies/flood-line-shelf/shelf.png) | Reuse | 16 |
| [glasswater-morning-sky/morning-sky.png](../studies/glasswater-morning-sky/morning-sky.png) | Reuse | 9 |
| [kelp-beds-fronds/fronds.png](../studies/kelp-beds-fronds/fronds.png) | Reuse | 9 |
| [lantern-fen-tunnel/tunnel.png](../studies/lantern-fen-tunnel/tunnel.png) | Reuse | 1 |
| [old-waterline-beacon/beacon.png](../studies/old-waterline-beacon/beacon.png) | Reuse | 2 |
| [old-waterline-chain/chain.png](../studies/old-waterline-chain/chain.png) | Reuse | 3 |
| [old-waterline-clouds/clouds.png](../studies/old-waterline-clouds/clouds.png) | Reuse | 14 |
| [old-waterline-current/current.png](../studies/old-waterline-current/current.png) | Reuse | 2 |
| [old-waterline-hills/hills.png](../studies/old-waterline-hills/hills.png) | Reuse | 3 |
| [old-waterline-island/island.png](../studies/old-waterline-island/island.png) | Reuse | 18 |
| [old-waterline-moon/moon.png](../studies/old-waterline-moon/moon.png) | Reuse | 1 |
| [old-waterline-post/post.png](../studies/old-waterline-post/post.png) | Reuse | 5 |
| [old-waterline-shell/shell.png](../studies/old-waterline-shell/shell.png) | Reuse | 11 |
| [old-waterline-skiff/skiff.png](../studies/old-waterline-skiff/skiff.png) | Reuse | 2 |
| [old-waterline-sky/sky.png](../studies/old-waterline-sky/sky.png) | Reuse | 1 |
| [old-waterline-staff/staff.png](../studies/old-waterline-staff/staff.png) | Reuse | 5 |
| [old-waterline-valve/valve.png](../studies/old-waterline-valve/valve.png) | Reuse | 9 |
| [old-waterline-water/water.png](../studies/old-waterline-water/water.png) | Reuse | 6 |
| [old-waterline-willow/willow.png](../studies/old-waterline-willow/willow.png) | Reuse | 12 |
| [outer-reef-mark/mark.png](../studies/outer-reef-mark/mark.png) | Reuse | 1 |
| [reef-buoy-mark/mark.png](../studies/reef-buoy-mark/mark.png) | Reuse | 2 |
| [reef-ledge-mark/mark.png](../studies/reef-ledge-mark/mark.png) | Reuse | 35 |
| [reef-strand-mark/mark.png](../studies/reef-strand-mark/mark.png) | Reuse | 9 |
| [root-clearing-lights/lights.png](../studies/root-clearing-lights/lights.png) | Reuse | 6 |
| [root-clearing-root/root.png](../studies/root-clearing-root/root.png) | Reuse | 1 |
| [shipyard-shelves-cradle/cradle.png](../studies/shipyard-shelves-cradle/cradle.png) | Reuse | 4 |
| [shipyard-shelves-crane/crane.png](../studies/shipyard-shelves-crane/crane.png) | Reuse | 2 |
| [shipyard-shelves-floe/floe.png](../studies/shipyard-shelves-floe/floe.png) | Reuse | 4 |
| [shipyard-shelves-gantry/gantry.png](../studies/shipyard-shelves-gantry/gantry.png) | Reuse | 15 |
| [shipyard-shelves-hull/hull.png](../studies/shipyard-shelves-hull/hull.png) | Reuse | 1 |
| [shipyard-shelves-peaks/peaks.png](../studies/shipyard-shelves-peaks/peaks.png) | Reuse | 3 |
| [shipyard-shelves-shelf/shelf.png](../studies/shipyard-shelves-shelf/shelf.png) | Reuse | 22 |
| [silver-saddles-bluff/bluff.png](../studies/silver-saddles-bluff/bluff.png) | Reuse | 10 |
| [silver-saddles-plumes/plumes.png](../studies/silver-saddles-plumes/plumes.png) | Reuse | 23 |
| [silver-saddles-sail/sail.png](../studies/silver-saddles-sail/sail.png) | Reuse | 2 |
| [silver-saddles-sea/sea.png](../studies/silver-saddles-sea/sea.png) | Reuse | 3 |
| [silver-saddles-spindle/spindle.png](../studies/silver-saddles-spindle/spindle.png) | Reuse | 3 |
| [silver-saddles-spur/spur.png](../studies/silver-saddles-spur/spur.png) | Reuse | 2 |
| [silver-saddles-winding/winding.png](../studies/silver-saddles-winding/winding.png) | Reuse | 2 |
| [snow-line-blade/blade.png](../studies/snow-line-blade/blade.png) | Reuse | 3 |
| [snow-line-crevasse/crevasse.png](../studies/snow-line-crevasse/crevasse.png) | Reuse | 10 |
| [snow-line-dawn/dawn.png](../studies/snow-line-dawn/dawn.png) | Reuse | 4 |
| [snow-line-glint/glint.png](../studies/snow-line-glint/glint.png) | Reuse | 29 |
| [snow-line-petals/petals.png](../studies/snow-line-petals/petals.png) | Reuse | 1 |
| [snow-line-shards/shards.png](../studies/snow-line-shards/shards.png) | Reuse | 9 |
| [snow-line-shore/shore.png](../studies/snow-line-shore/shore.png) | Reuse | 2 |
| [storm-crowns-flurry/flurry.png](../studies/storm-crowns-flurry/flurry.png) | Reuse | 10 |
| [storm-crowns-pine/pine.png](../studies/storm-crowns-pine/pine.png) | Reuse | 1 |
| [storm-crowns-squall/squall.png](../studies/storm-crowns-squall/squall.png) | Reuse | 1 |
| [violet-grove-bead/bead.png](../studies/violet-grove-bead/bead.png) | Reuse | 9 |
| [violet-grove-gate/gate.png](../studies/violet-grove-gate/gate.png) | Reuse | 2 |
