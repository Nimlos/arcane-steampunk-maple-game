# Hunting grounds · Set 7

The owner selected the [ten studio paintings](../../production/world-map/hunts-7.md)
on 1 January 2027 and approved all ten Walk 01 assemblies on 2 January.
The [connected routes](../../production/world-map/hunts-7.md#play-in-the-game)
use the platforms and animation from the walks at `/#world/hunts-7`.
Monsters and audio are deferred.

## Environment inventory

The 49 views use **111 distinct drawings**. 16 are new Pixelaite
studies and 95 are existing drawings reused without changes. The assemblies
use 680 placements. 264 have a strip, motion keys or both.
Each strip counts once. The figures exclude the Traveller, interface and references.
Rows count unique sources per route, so shared assets contribute to more than one row.

| Ground | View | Screens | Tops | New | Reused | Placements | Moving | East / west jumps |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Paper Fleet](../scenes/paper-fleet/) | 3 | 4 | 8 | 2 | 25 | 65 | 21 | 6 / 6 |
| [Bell Shadow](../scenes/bell-shadow/) | 4 | 5 | 12 | 2 | 17 | 59 | 22 | 9 / 9 |
| [Ember Fold](../scenes/ember-fold/) | 3 | 4 | 9 | 2 | 21 | 63 | 25 | 6 / 7 |
| [Sunken Noon](../scenes/sunken-noon/) | 3 | 5 | 10 | 2 | 14 | 47 | 9 | 8 / 8 |
| [Needle Eye](../scenes/needle-eye/) | 3 | 5 | 12 | 1 | 21 | 69 | 27 | 10 / 9 |
| [Fog Window](../scenes/fog-window/) | 4 | 6 | 12 | 2 | 18 | 83 | 38 | 10 / 11 |
| [Tide Glass](../scenes/tide-glass/) | 3 | 5 | 10 | 1 | 19 | 83 | 45 | 8 / 8 |
| [Seedfall](../scenes/seedfall/) | 2 | 4 | 10 | 2 | 24 | 70 | 19 | 7 / 7 |
| [Kiln Mouth](../scenes/kiln-mouth/) | 3 | 5 | 12 | 2 | 16 | 77 | 40 | 9 / 9 |
| [Whale Stair](../scenes/whale-stair/) | 3 | 6 | 13 | 2 | 19 | 64 | 18 | 10 / 11 |

## Assembly decisions

- The paper boats rock at different phases on a 12-frame strip. The whole fleet travels past the fixed reel on an 18.5 second loop. The reset occurs at zero opacity.
- A separate 12-frame clapper swings on a fixed pivot. Needle Eye uses a 12-frame strip with the point held still while the cloth lifts. All three strips use 200 ms frames.
- Sunken Noon scrolls the reflection at half camera speed beneath a fixed bridge. Fog Window moves two veils in opposite directions between the beacon and the telescope.
- The shelter and the kiln share the same light pool at different scales. Only its opacity changes. The seed and basket use separate drawings so the basket stays still during the drift.
- Platforms use the collision top at player depth. Moving a shelf leaves complete scenery behind it. The scene files give the world coordinates, scale, scroll ratios and motion keys for every placement.

## Route verification

- Walk 01 has 108 optional platforms over an uninterrupted return path. Each featured view starts with the Traveller centred. The guided round trip starts at the entrance.
- The automated runs used the current player tuning. The counts above use a 48 px takeoff. With a 42, 48 or 54 px lead, all landings supported the full width of the body going both ways. Walking off either lip of every platform recovered to the floor, sometimes via a lower shelf.
- The native loader exercised each exported scene and its empty route. The browser check sampled the camera every 80 px and 32 motion phases at each featured stop. No uncovered pixels were found. These checks cover unpopulated traversal. Encounters and controller feel await playtesting.

## Drawing sources

| Drawing | Treatment | Placements |
| --- | --- | ---: |
| [bell-shadow-mark/mark.png](../studies/bell-shadow-mark/mark.png) | New | 1 |
| [bell-tongue-mark/mark.png](../studies/bell-tongue-mark/mark.png) | New | 1 |
| [catch-basket-mark/mark.png](../studies/catch-basket-mark/mark.png) | New | 1 |
| [ember-fold-mark/mark.png](../studies/ember-fold-mark/mark.png) | New | 1 |
| [finish-cord-mark/mark.png](../studies/finish-cord-mark/mark.png) | New | 1 |
| [fog-veil-mark/mark.png](../studies/fog-veil-mark/mark.png) | New | 12 |
| [fog-window-mark/mark.png](../studies/fog-window-mark/mark.png) | New | 2 |
| [hearth-spill-mark/mark.png](../studies/hearth-spill-mark/mark.png) | New | 2 |
| [kiln-mouth-mark/mark.png](../studies/kiln-mouth-mark/mark.png) | New | 1 |
| [needle-eye-mark/mark.png](../studies/needle-eye-mark/mark.png) | New | 1 |
| [paper-fleet-mark/mark.png](../studies/paper-fleet-mark/mark.png) | New | 1 |
| [river-span-mark/mark.png](../studies/river-span-mark/mark.png) | New | 5 |
| [seedfall-mark/mark.png](../studies/seedfall-mark/mark.png) | New | 1 |
| [sunken-noon-mark/mark.png](../studies/sunken-noon-mark/mark.png) | New | 3 |
| [tide-glass-mark/mark.png](../studies/tide-glass-mark/mark.png) | New | 5 |
| [whale-stair-mark/mark.png](../studies/whale-stair-mark/mark.png) | New | 1 |
| [alder-bank-tree/tree.png](../studies/alder-bank-tree/tree.png) | Reuse | 1 |
| [black-fingers-mark/mark.png](../studies/black-fingers-mark/mark.png) | Reuse | 1 |
| [bobbin-bank-shuttle/shuttle.png](../studies/bobbin-bank-shuttle/shuttle.png) | Reuse | 1 |
| [bobbin-bank-skein/skein.png](../studies/bobbin-bank-skein/skein.png) | Reuse | 2 |
| [braided-stream-arch/arch.png](../studies/braided-stream-arch/arch.png) | Reuse | 1 |
| [cone-lee-mark/mark.png](../studies/cone-lee-mark/mark.png) | Reuse | 1 |
| [cooled-flows-columns/columns.png](../studies/cooled-flows-columns/columns.png) | Reuse | 11 |
| [cooled-flows-ember/ember.png](../studies/cooled-flows-ember/ember.png) | Reuse | 5 |
| [cooled-flows-landing/landing.png](../studies/cooled-flows-landing/landing.png) | Reuse | 12 |
| [cooled-flows-spray/spray.png](../studies/cooled-flows-spray/spray.png) | Reuse | 7 |
| [cooled-flows-steam/steam.png](../studies/cooled-flows-steam/steam.png) | Reuse | 7 |
| [cooled-flows-wave/wave.png](../studies/cooled-flows-wave/wave.png) | Reuse | 5 |
| [drying-canopy-crook/crook.png](../studies/drying-canopy-crook/crook.png) | Reuse | 1 |
| [drying-canopy-headland/headland.png](../studies/drying-canopy-headland/headland.png) | Reuse | 15 |
| [drying-canopy-mirror/mirror.png](../studies/drying-canopy-mirror/mirror.png) | Reuse | 1 |
| [fern-pools/arch.png](../studies/fern-pools/arch.png) | Reuse | 1 |
| [fern-pools/bank.png](../studies/fern-pools/bank.png) | Reuse | 8 |
| [fern-pools/crown.png](../studies/fern-pools/crown.png) | Reuse | 17 |
| [fern-pools/current.png](../studies/fern-pools/current.png) | Reuse | 2 |
| [fern-pools/drips.png](../studies/fern-pools/drips.png) | Reuse | 3 |
| [fern-pools/falls.png](../studies/fern-pools/falls.png) | Reuse | 1 |
| [fern-pools/fern.png](../studies/fern-pools/fern.png) | Reuse | 16 |
| [fern-pools/glitter.png](../studies/fern-pools/glitter.png) | Reuse | 11 |
| [fern-pools/grass.png](../studies/fern-pools/grass.png) | Reuse | 8 |
| [fern-pools/lilac.png](../studies/fern-pools/lilac.png) | Reuse | 8 |
| [fern-pools/mist.png](../studies/fern-pools/mist.png) | Reuse | 25 |
| [fern-pools/rays.png](../studies/fern-pools/rays.png) | Reuse | 2 |
| [fern-pools/ridge.png](../studies/fern-pools/ridge.png) | Reuse | 1 |
| [fern-pools/ring.png](../studies/fern-pools/ring.png) | Reuse | 11 |
| [fern-pools/trees.png](../studies/fern-pools/trees.png) | Reuse | 4 |
| [fern-pools/understory.png](../studies/fern-pools/understory.png) | Reuse | 4 |
| [fern-pools/wake.png](../studies/fern-pools/wake.png) | Reuse | 10 |
| [fern-route/cascade.png](../studies/fern-route/cascade.png) | Reuse | 3 |
| [fern-route/ledge.png](../studies/fern-route/ledge.png) | Reuse | 20 |
| [fern-route/trunk.png](../studies/fern-route/trunk.png) | Reuse | 6 |
| [floating-orchards-lagoon/lagoon.png](../studies/floating-orchards-lagoon/lagoon.png) | Reuse | 1 |
| [floating-stones-shade/shade.png](../studies/floating-stones-shade/shade.png) | Reuse | 1 |
| [floating-stones-shelf/shelf.png](../studies/floating-stones-shelf/shelf.png) | Reuse | 18 |
| [fog-teeth-mark/mark.png](../studies/fog-teeth-mark/mark.png) | Reuse | 1 |
| [glasswater-morning-sky/morning-sky.png](../studies/glasswater-morning-sky/morning-sky.png) | Reuse | 9 |
| [gust-gates-mark/mark.png](../studies/gust-gates-mark/mark.png) | Reuse | 1 |
| [harbour-halo-mark/mark.png](../studies/harbour-halo-mark/mark.png) | Reuse | 1 |
| [kelp-beds-fronds/fronds.png](../studies/kelp-beds-fronds/fronds.png) | Reuse | 3 |
| [kite-weir-net/net.png](../studies/kite-weir-net/net.png) | Reuse | 1 |
| [lagoon-eye-mark/mark.png](../studies/lagoon-eye-mark/mark.png) | Reuse | 1 |
| [meltwater-cove-mark/mark.png](../studies/meltwater-cove-mark/mark.png) | Reuse | 2 |
| [old-waterline-beacon/beacon.png](../studies/old-waterline-beacon/beacon.png) | Reuse | 2 |
| [old-waterline-clouds/clouds.png](../studies/old-waterline-clouds/clouds.png) | Reuse | 15 |
| [old-waterline-flowers/flowers.png](../studies/old-waterline-flowers/flowers.png) | Reuse | 5 |
| [old-waterline-hills/hills.png](../studies/old-waterline-hills/hills.png) | Reuse | 3 |
| [old-waterline-island/island.png](../studies/old-waterline-island/island.png) | Reuse | 12 |
| [old-waterline-leaves/leaves.png](../studies/old-waterline-leaves/leaves.png) | Reuse | 1 |
| [old-waterline-moon/moon.png](../studies/old-waterline-moon/moon.png) | Reuse | 1 |
| [old-waterline-post/post.png](../studies/old-waterline-post/post.png) | Reuse | 14 |
| [old-waterline-shell/shell.png](../studies/old-waterline-shell/shell.png) | Reuse | 4 |
| [old-waterline-sky/sky.png](../studies/old-waterline-sky/sky.png) | Reuse | 1 |
| [old-waterline-staff/staff.png](../studies/old-waterline-staff/staff.png) | Reuse | 4 |
| [old-waterline-water/water.png](../studies/old-waterline-water/water.png) | Reuse | 8 |
| [old-waterline-willow/willow.png](../studies/old-waterline-willow/willow.png) | Reuse | 3 |
| [outer-reef-mark/mark.png](../studies/outer-reef-mark/mark.png) | Reuse | 1 |
| [plume-steps-mark/mark.png](../studies/plume-steps-mark/mark.png) | Reuse | 1 |
| [pollen-hollow-mark/mark.png](../studies/pollen-hollow-mark/mark.png) | Reuse | 1 |
| [reef-buoy-mark/mark.png](../studies/reef-buoy-mark/mark.png) | Reuse | 1 |
| [reef-ledge-mark/mark.png](../studies/reef-ledge-mark/mark.png) | Reuse | 15 |
| [root-clearing-lights/lights.png](../studies/root-clearing-lights/lights.png) | Reuse | 9 |
| [root-clearing-root/root.png](../studies/root-clearing-root/root.png) | Reuse | 1 |
| [root-pool-mark/mark.png](../studies/root-pool-mark/mark.png) | Reuse | 1 |
| [sail-pocket-mark/mark.png](../studies/sail-pocket-mark/mark.png) | Reuse | 1 |
| [shell-meadow-mark/mark.png](../studies/shell-meadow-mark/mark.png) | Reuse | 1 |
| [shipyard-shelves-cradle/cradle.png](../studies/shipyard-shelves-cradle/cradle.png) | Reuse | 2 |
| [shipyard-shelves-floe/floe.png](../studies/shipyard-shelves-floe/floe.png) | Reuse | 11 |
| [shipyard-shelves-gantry/gantry.png](../studies/shipyard-shelves-gantry/gantry.png) | Reuse | 48 |
| [shipyard-shelves-peaks/peaks.png](../studies/shipyard-shelves-peaks/peaks.png) | Reuse | 4 |
| [shipyard-shelves-shelf/shelf.png](../studies/shipyard-shelves-shelf/shelf.png) | Reuse | 32 |
| [shipyard-shelves-slate/slate.png](../studies/shipyard-shelves-slate/slate.png) | Reuse | 6 |
| [silver-saddles-bluff/bluff.png](../studies/silver-saddles-bluff/bluff.png) | Reuse | 10 |
| [silver-saddles-plumes/plumes.png](../studies/silver-saddles-plumes/plumes.png) | Reuse | 15 |
| [silver-saddles-sail/sail.png](../studies/silver-saddles-sail/sail.png) | Reuse | 2 |
| [silver-saddles-sea/sea.png](../studies/silver-saddles-sea/sea.png) | Reuse | 3 |
| [silver-saddles-spindle/spindle.png](../studies/silver-saddles-spindle/spindle.png) | Reuse | 4 |
| [silver-saddles-spur/spur.png](../studies/silver-saddles-spur/spur.png) | Reuse | 2 |
| [silver-saddles-winding/winding.png](../studies/silver-saddles-winding/winding.png) | Reuse | 2 |
| [snow-line-blade/blade.png](../studies/snow-line-blade/blade.png) | Reuse | 2 |
| [snow-line-crevasse/crevasse.png](../studies/snow-line-crevasse/crevasse.png) | Reuse | 10 |
| [snow-line-dawn/dawn.png](../studies/snow-line-dawn/dawn.png) | Reuse | 2 |
| [snow-line-glint/glint.png](../studies/snow-line-glint/glint.png) | Reuse | 52 |
| [snow-line-petals/petals.png](../studies/snow-line-petals/petals.png) | Reuse | 5 |
| [snow-line-shards/shards.png](../studies/snow-line-shards/shards.png) | Reuse | 10 |
| [snow-line-shore/shore.png](../studies/snow-line-shore/shore.png) | Reuse | 5 |
| [storm-crowns-cone/cone.png](../studies/storm-crowns-cone/cone.png) | Reuse | 5 |
| [storm-crowns-flurry/flurry.png](../studies/storm-crowns-flurry/flurry.png) | Reuse | 19 |
| [storm-crowns-needles/needles.png](../studies/storm-crowns-needles/needles.png) | Reuse | 5 |
| [storm-crowns-pine/pine.png](../studies/storm-crowns-pine/pine.png) | Reuse | 5 |
| [storm-crowns-squall/squall.png](../studies/storm-crowns-squall/squall.png) | Reuse | 2 |
| [survey-sled-mark/mark.png](../studies/survey-sled-mark/mark.png) | Reuse | 2 |
