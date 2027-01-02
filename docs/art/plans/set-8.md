# Hunting grounds · Set 8

The owner selected the [ten studio paintings](../../production/world-map/hunts-8.md)
on 2 January 2027. Walk 01 is ready for owner review on the private desk at
`/#world/hunts-8`. The [proposed branches](../../production/world-map/hunt-proposals.json)
stay out of the connected game until integration. Monsters and audio are deferred.

## Environment inventory

The 51 views use **115 distinct drawings**. 16 are new Pixelaite
studies and 99 are existing drawings reused without changes. The assemblies
use 705 placements. 294 have a strip, motion keys or both.
Each strip counts once. The figures exclude the Traveller, interface and references.
Rows count unique sources per route, so shared assets contribute to more than one row.

| Ground | View | Screens | Tops | New | Reused | Placements | Moving | East / west jumps |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Foam Crown](../scenes/foam-crown/) | 3 | 4 | 9 | 2 | 20 | 64 | 29 | 7 / 6 |
| [Satin Sleep](../scenes/satin-sleep/) | 3 | 5 | 10 | 1 | 26 | 95 | 33 | 9 / 8 |
| [Wind Score](../scenes/wind-score/) | 3 | 4 | 9 | 2 | 17 | 62 | 28 | 7 / 6 |
| [Blue Post](../scenes/blue-post/) | 3 | 5 | 10 | 2 | 21 | 69 | 28 | 8 / 8 |
| [Sky Anchor](../scenes/sky-anchor/) | 4 | 6 | 13 | 1 | 15 | 73 | 42 | 10 / 10 |
| [Honey Lock](../scenes/honey-lock/) | 3 | 5 | 12 | 2 | 24 | 73 | 23 | 9 / 9 |
| [Night Skate](../scenes/night-skate/) | 4 | 6 | 9 | 4 | 7 | 64 | 33 | 8 / 8 |
| [Last Grain](../scenes/last-grain/) | 3 | 5 | 12 | 1 | 14 | 58 | 18 | 9 / 9 |
| [Still Launch](../scenes/still-launch/) | 3 | 5 | 10 | 2 | 16 | 56 | 14 | 8 / 8 |
| [Pearl Gate](../scenes/pearl-gate/) | 4 | 6 | 13 | 1 | 21 | 91 | 46 | 10 / 11 |

## Assembly decisions

- In Foam Crown a 12-frame spray loop runs at 200 ms per frame. The vent and rocks stay fixed while separate droplets arc over the lookout.
- The five pennants share one animated drawing. Each cloth starts behind a brass fitting. A timing offset carries the gust up the row.
- The ice on Night Skate slides past the fixed hills and reflected sky. The empty middle of the featured view stays open for running.
- The reflected light advances down the stream in Honey Lock and the grain highlights fall through the narrow neck in Last Grain. The two containers stay fixed.
- The sky islands move with their turf. The anchor stays above the runner at its lowest point. The ice and the ribbon in Blue Post stay still while a glint travels up the crack.
- Platforms use the collision top at player depth. Moving a shelf leaves complete scenery behind it. The scene files give the world coordinates, scale, scroll ratios and motion keys for every placement.

## Route verification

- Walk 01 has 107 optional platforms over an uninterrupted return path. Each featured view starts with the Traveller centred. The guided round trip starts at the entrance.
- The automated runs used the current player tuning. The counts above use a 48 px takeoff. With a 42, 48 or 54 px lead, all landings supported the full width of the body going both ways. Walking off either lip of every platform recovered to the floor, sometimes via a lower shelf.
- The native loader exercised each exported scene and its empty route. The browser check sampled the camera every 80 px and 32 motion phases at each featured stop. No uncovered pixels were found. These checks cover unpopulated traversal. Encounters and controller feel await playtesting.

## Drawing sources

| Drawing | Treatment | Placements |
| --- | --- | ---: |
| [blue-post-mark/mark.png](../studies/blue-post-mark/mark.png) | New | 1 |
| [foam-crown-mark/mark.png](../studies/foam-crown-mark/mark.png) | New | 1 |
| [honey-lock-mark/mark.png](../studies/honey-lock-mark/mark.png) | New | 1 |
| [last-grain-mark/mark.png](../studies/last-grain-mark/mark.png) | New | 1 |
| [night-skate-mark/mark.png](../studies/night-skate-mark/mark.png) | New | 1 |
| [pearl-gate-mark/mark.png](../studies/pearl-gate-mark/mark.png) | New | 1 |
| [pipe-flag-mark/mark.png](../studies/pipe-flag-mark/mark.png) | New | 7 |
| [post-bench-mark/mark.png](../studies/post-bench-mark/mark.png) | New | 1 |
| [salt-crust-mark/mark.png](../studies/salt-crust-mark/mark.png) | New | 7 |
| [satin-sleep-mark/mark.png](../studies/satin-sleep-mark/mark.png) | New | 1 |
| [skate-ice-mark/mark.png](../studies/skate-ice-mark/mark.png) | New | 6 |
| [skate-post-mark/mark.png](../studies/skate-post-mark/mark.png) | New | 2 |
| [sky-anchor-mark/mark.png](../studies/sky-anchor-mark/mark.png) | New | 1 |
| [still-launch-mark/mark.png](../studies/still-launch-mark/mark.png) | New | 1 |
| [wharf-run-mark/mark.png](../studies/wharf-run-mark/mark.png) | New | 9 |
| [wind-score-mark/mark.png](../studies/wind-score-mark/mark.png) | New | 1 |
| [bobbin-bank-skein/skein.png](../studies/bobbin-bank-skein/skein.png) | Reuse | 1 |
| [catch-basket-mark/mark.png](../studies/catch-basket-mark/mark.png) | Reuse | 1 |
| [cooled-flows-spray/spray.png](../studies/cooled-flows-spray/spray.png) | Reuse | 8 |
| [dew-vault-mark/mark.png](../studies/dew-vault-mark/mark.png) | Reuse | 1 |
| [dry-aqueduct-mark/mark.png](../studies/dry-aqueduct-mark/mark.png) | Reuse | 1 |
| [dry-wash-mark/mark.png](../studies/dry-wash-mark/mark.png) | Reuse | 1 |
| [drying-canopy-headland/headland.png](../studies/drying-canopy-headland/headland.png) | Reuse | 4 |
| [ember-fold-mark/mark.png](../studies/ember-fold-mark/mark.png) | Reuse | 1 |
| [expedition-evening/evening.png](../studies/expedition-evening/evening.png) | Reuse | 1 |
| [far-breaker-mark/mark.png](../studies/far-breaker-mark/mark.png) | Reuse | 1 |
| [fern-pools/bank.png](../studies/fern-pools/bank.png) | Reuse | 5 |
| [fern-pools/boulder.png](../studies/fern-pools/boulder.png) | Reuse | 1 |
| [fern-pools/coral.png](../studies/fern-pools/coral.png) | Reuse | 2 |
| [fern-pools/crown.png](../studies/fern-pools/crown.png) | Reuse | 12 |
| [fern-pools/current.png](../studies/fern-pools/current.png) | Reuse | 1 |
| [fern-pools/drips.png](../studies/fern-pools/drips.png) | Reuse | 1 |
| [fern-pools/fern.png](../studies/fern-pools/fern.png) | Reuse | 4 |
| [fern-pools/glitter.png](../studies/fern-pools/glitter.png) | Reuse | 7 |
| [fern-pools/grass.png](../studies/fern-pools/grass.png) | Reuse | 5 |
| [fern-pools/lilac.png](../studies/fern-pools/lilac.png) | Reuse | 6 |
| [fern-pools/mist.png](../studies/fern-pools/mist.png) | Reuse | 25 |
| [fern-pools/rays.png](../studies/fern-pools/rays.png) | Reuse | 2 |
| [fern-pools/trees.png](../studies/fern-pools/trees.png) | Reuse | 4 |
| [fern-pools/understory.png](../studies/fern-pools/understory.png) | Reuse | 4 |
| [fern-route/trunk.png](../studies/fern-route/trunk.png) | Reuse | 4 |
| [floating-orchards-crown/crown.png](../studies/floating-orchards-crown/crown.png) | Reuse | 5 |
| [floating-orchards-lagoon/lagoon.png](../studies/floating-orchards-lagoon/lagoon.png) | Reuse | 2 |
| [floating-orchards-orange/orange.png](../studies/floating-orchards-orange/orange.png) | Reuse | 5 |
| [floating-orchards-raft/raft.png](../studies/floating-orchards-raft/raft.png) | Reuse | 1 |
| [floating-orchards-trunk/trunk.png](../studies/floating-orchards-trunk/trunk.png) | Reuse | 1 |
| [floating-stones-crest/crest.png](../studies/floating-stones-crest/crest.png) | Reuse | 7 |
| [floating-stones-lift/lift.png](../studies/floating-stones-lift/lift.png) | Reuse | 1 |
| [floating-stones-shade/shade.png](../studies/floating-stones-shade/shade.png) | Reuse | 2 |
| [floating-stones-shelf/shelf.png](../studies/floating-stones-shelf/shelf.png) | Reuse | 18 |
| [floating-stones-slab/slab.png](../studies/floating-stones-slab/slab.png) | Reuse | 7 |
| [floating-stones-tendril/tendril.png](../studies/floating-stones-tendril/tendril.png) | Reuse | 3 |
| [flood-line-belt/belt.png](../studies/flood-line-belt/belt.png) | Reuse | 3 |
| [flood-line-cistern/cistern.png](../studies/flood-line-cistern/cistern.png) | Reuse | 1 |
| [flood-line-dust/dust.png](../studies/flood-line-dust/dust.png) | Reuse | 10 |
| [flood-line-horn/horn.png](../studies/flood-line-horn/horn.png) | Reuse | 2 |
| [flood-line-mesa/mesa.png](../studies/flood-line-mesa/mesa.png) | Reuse | 15 |
| [flood-line-sand/sand.png](../studies/flood-line-sand/sand.png) | Reuse | 5 |
| [flood-line-shelf/shelf.png](../studies/flood-line-shelf/shelf.png) | Reuse | 34 |
| [fog-window-mark/mark.png](../studies/fog-window-mark/mark.png) | Reuse | 1 |
| [glasswater-morning-sky/morning-sky.png](../studies/glasswater-morning-sky/morning-sky.png) | Reuse | 9 |
| [hearth-spill-mark/mark.png](../studies/hearth-spill-mark/mark.png) | Reuse | 1 |
| [kelp-beds-fronds/fronds.png](../studies/kelp-beds-fronds/fronds.png) | Reuse | 6 |
| [kite-weir-net/net.png](../studies/kite-weir-net/net.png) | Reuse | 1 |
| [lagoon-eye-mark/mark.png](../studies/lagoon-eye-mark/mark.png) | Reuse | 1 |
| [loom-reach-silk/silk.png](../studies/loom-reach-silk/silk.png) | Reuse | 2 |
| [low-sky-mark/mark.png](../studies/low-sky-mark/mark.png) | Reuse | 1 |
| [meltwater-cove-mark/mark.png](../studies/meltwater-cove-mark/mark.png) | Reuse | 1 |
| [old-moorings-mark/mark.png](../studies/old-moorings-mark/mark.png) | Reuse | 1 |
| [old-waterline-brass/brass.png](../studies/old-waterline-brass/brass.png) | Reuse | 1 |
| [old-waterline-chain/chain.png](../studies/old-waterline-chain/chain.png) | Reuse | 1 |
| [old-waterline-clouds/clouds.png](../studies/old-waterline-clouds/clouds.png) | Reuse | 20 |
| [old-waterline-flowers/flowers.png](../studies/old-waterline-flowers/flowers.png) | Reuse | 6 |
| [old-waterline-hills/hills.png](../studies/old-waterline-hills/hills.png) | Reuse | 3 |
| [old-waterline-island/island.png](../studies/old-waterline-island/island.png) | Reuse | 19 |
| [old-waterline-post/post.png](../studies/old-waterline-post/post.png) | Reuse | 7 |
| [old-waterline-shell/shell.png](../studies/old-waterline-shell/shell.png) | Reuse | 3 |
| [old-waterline-sky/sky.png](../studies/old-waterline-sky/sky.png) | Reuse | 2 |
| [old-waterline-staff/staff.png](../studies/old-waterline-staff/staff.png) | Reuse | 2 |
| [old-waterline-valve/valve.png](../studies/old-waterline-valve/valve.png) | Reuse | 2 |
| [old-waterline-water/water.png](../studies/old-waterline-water/water.png) | Reuse | 8 |
| [old-waterline-willow/willow.png](../studies/old-waterline-willow/willow.png) | Reuse | 2 |
| [outer-reef-mark/mark.png](../studies/outer-reef-mark/mark.png) | Reuse | 1 |
| [pollen-hollow-mark/mark.png](../studies/pollen-hollow-mark/mark.png) | Reuse | 1 |
| [reef-buoy-mark/mark.png](../studies/reef-buoy-mark/mark.png) | Reuse | 2 |
| [reef-ledge-mark/mark.png](../studies/reef-ledge-mark/mark.png) | Reuse | 18 |
| [reef-strand-mark/mark.png](../studies/reef-strand-mark/mark.png) | Reuse | 6 |
| [root-clearing-lights/lights.png](../studies/root-clearing-lights/lights.png) | Reuse | 11 |
| [sail-pocket-mark/mark.png](../studies/sail-pocket-mark/mark.png) | Reuse | 1 |
| [shell-meadow-mark/mark.png](../studies/shell-meadow-mark/mark.png) | Reuse | 1 |
| [shipyard-shelves-cradle/cradle.png](../studies/shipyard-shelves-cradle/cradle.png) | Reuse | 1 |
| [shipyard-shelves-floe/floe.png](../studies/shipyard-shelves-floe/floe.png) | Reuse | 2 |
| [shipyard-shelves-gantry/gantry.png](../studies/shipyard-shelves-gantry/gantry.png) | Reuse | 64 |
| [shipyard-shelves-peaks/peaks.png](../studies/shipyard-shelves-peaks/peaks.png) | Reuse | 3 |
| [shipyard-shelves-shelf/shelf.png](../studies/shipyard-shelves-shelf/shelf.png) | Reuse | 31 |
| [silver-saddles-bluff/bluff.png](../studies/silver-saddles-bluff/bluff.png) | Reuse | 10 |
| [silver-saddles-plumes/plumes.png](../studies/silver-saddles-plumes/plumes.png) | Reuse | 19 |
| [silver-saddles-sail/sail.png](../studies/silver-saddles-sail/sail.png) | Reuse | 2 |
| [silver-saddles-sea/sea.png](../studies/silver-saddles-sea/sea.png) | Reuse | 3 |
| [silver-saddles-spindle/spindle.png](../studies/silver-saddles-spindle/spindle.png) | Reuse | 4 |
| [silver-saddles-spur/spur.png](../studies/silver-saddles-spur/spur.png) | Reuse | 2 |
| [silver-saddles-winding/winding.png](../studies/silver-saddles-winding/winding.png) | Reuse | 3 |
| [snow-line-blade/blade.png](../studies/snow-line-blade/blade.png) | Reuse | 3 |
| [snow-line-crevasse/crevasse.png](../studies/snow-line-crevasse/crevasse.png) | Reuse | 5 |
| [snow-line-dawn/dawn.png](../studies/snow-line-dawn/dawn.png) | Reuse | 2 |
| [snow-line-glint/glint.png](../studies/snow-line-glint/glint.png) | Reuse | 112 |
| [snow-line-petals/petals.png](../studies/snow-line-petals/petals.png) | Reuse | 14 |
| [snow-line-shards/shards.png](../studies/snow-line-shards/shards.png) | Reuse | 4 |
| [snow-line-shore/shore.png](../studies/snow-line-shore/shore.png) | Reuse | 3 |
| [spillways-mark/mark.png](../studies/spillways-mark/mark.png) | Reuse | 1 |
| [split-lagoon-mark/mark.png](../studies/split-lagoon-mark/mark.png) | Reuse | 1 |
| [storm-crowns-pine/pine.png](../studies/storm-crowns-pine/pine.png) | Reuse | 2 |
| [supper-bend-mark/mark.png](../studies/supper-bend-mark/mark.png) | Reuse | 1 |
| [survey-sled-mark/mark.png](../studies/survey-sled-mark/mark.png) | Reuse | 2 |
| [violet-grove-bead/bead.png](../studies/violet-grove-bead/bead.png) | Reuse | 3 |
