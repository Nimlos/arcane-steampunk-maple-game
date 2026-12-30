# Shelves above the shipyards · N03/I1

## Experience

Race a shoal along the sunlit edge of a glacial inlet. Climb to spot the next ripple. Regroup beneath a half-built ship. Try this hunt at levels 16–24.

## Route

Try five 640 × 360 screens over 3,200 px. Levels, length and links remain open.

- Walk right from Northern shipyards. On screen one, keep the dry dock safe as far as the hanging hook. Sight the distant falls.
- On screen two, follow the shoal past three short shelves of blue slate. Leave a quiet stretch between the last two for turning back.
- On screen three, take the low path or jump across three one-way timber staging decks. Try 128 px tops with 32 px gaps, 56 px above the path at either end and another 48 px up in the middle. Keep the stone bank continuous and visible below every gap. Leave room for the 48 px Traveller to recover at both ends.
- On screen four, hunt beside the trickle where meltwater fans across the salt shallows. Look back for the copper prow above the snow.
- Turn at a sheltered cove on screen five. Leave onward links open. Follow the shoal left and walk home without jumping.

## Landmarks

The prow curls towards home. Keep the dock steps behind the pale walking edge at y254. The last snow clings to seams just above the tide.

## Audio

Crossfade from the yard into a broad horn call over a rippling synth bass. Reverse on leaving. Let the loop run through fights and the turn at the cove. Trade the soft clink of the swinging hook for surf as the dock recedes. Let one cliff bird call into the gaps and hear two echoes.

Reuse firm steps on slate. Give staging a hollow knock. In either direction, play the departure surface at push-off and a heavier contact on landing. Skip push-off on falls. On repeat hunts, check that a sharp hit and a low hurt thump carry over the surf.

## Art inventory

Estimate 27 unique environment pieces for screen one, with 3 reuse candidates, 6 adaptations and 18 new pieces. Count repeats once.

- 9 distant pieces. Reuse expedition-orchard-air sun.lua. Adapt Glasswater morning-sky.lua and water-surface.lua plus fern-pools broad-pour.lua. Add peaks, valley wall, headland, mist and drifting ice.
- 9 dock pieces. Add a 350 px ribbed hull, cradle, lift pipe, liquid mana, crane, hook, scaffold, stepped hillside and fir. Swing each hook over six seconds.
- 5 bank pieces. Reuse fern-pools grass.lua. Add paving, slate face, snow patches and rock slabs.
- 4 surf pieces. Reuse fern-pools current.lua. Adapt glitter.lua, foam.lua and spray.lua for staggered three-second waves.

## Review

Can you pick out the safe meeting spot from the water’s edge?

## Environment commission

On 30 December 2026 the owner approved the painting in `shipyard-shelves-concept.1`
for the first environment pass. Use the [registered target](../../art/targets/shipyard-shelves-v1.png)
for view 1 of 5 at camera X 0. Open ribs, copper scroll and strips of snow above the fjord must remain legible
at 640 × 360. Keep the 48 px Traveller clear at y254.
The movement sketch is a scale guide. Scene approval, the full route,
encounters, audio and game integration remain separate.

Visual target: shipyard-shelves-v1

### Walkable assembly · 01

The [assembly](../../art/scenes/shipyard-shelves/README.md) covers 5 screens
and 3,200 px. The [layout](../../art/scenes/shipyard-shelves/scene.json) uses
23 environment drawings in 110 placements. Compare the painting
at camera X 0. This pass uses 7 new drawings or
adaptations and 16 sources already available, including the first landmark.
The [walk](walk.json) uses the Traveller alone. Review the private revision
`shipyard-shelves-walk.1` before connecting the route.

For the current pass, use the [route record](../world-map/hunts.json)
for collision. The continuous bank sits at y256. The 6 one-way
tops align with the 16 px terrain grid. The concept dimensions and inventory
above record the earlier proposal. Keep encounters and sound deferred.
The map link is a proposed approach. The exported room has no live exits.

**Review question**  Can you pick out the blue slate landings and return beneath the staging?

### Motion review · 02

Open `shipyard-shelves-walk.2` on the private desk. **Replay motion** returns to
view 1 at time zero. Watch the six-second hook swing. Look for ice sliding across the inlet, especially at the meltwater fan.

This [revision](../../art/scenes/shipyard-shelves/README.md) uses 25 drawings in
120 placements, of which 79 move or change appearance. The terrain
and route remain as in 01. Encounters and sound stay deferred.

**Review question**  Can you follow the drifting ice without losing the outline of the dock?

### Platform review · 03

The current [scene](../../art/scenes/shipyard-shelves/README.md) adds 8 one-way
platforms to the original 6, for 14 across 5 screens. All are reachable
from both directions. The [route](../world-map/hunts.json) keeps a clear
path along the bank at y256. Follow the short scaffold, cross the dock and climb to the high shelf above the cove.

Open `shipyard-shelves-walk.3` on the private desk. **Guided walk**
visits the raised paths on the way out and returns below. **Ledges**
shows the collision tops. The original scenery and animation remain in
place. The current [walk settings](walk.json) supersede earlier layout notes.

**Review question**  Can you spot the next jump as the gantries give way to slate?
