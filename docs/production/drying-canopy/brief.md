# The drying canopy · N11/P1

## Experience

Wait beside the pilots’ mirror for a glider to open its wings in the afternoon sun. From the bank, spot its next landing by the shower of dew. Try this sheltered stretch of the Fog peninsulas for hunters at levels 140–165.

## Route

Propose five 640 × 360 screens over 3,200 px. Keep length, levels and links open.

- Leave Town 13, Glider care, on screen one. Meet under the first dry leaves before the fog thins.
- On screen two, watch for short flights over the grass. Jump 48 px onto a 112 px root shelf ending at the screen edge.
- Jump a 32 px gap and rise another 56 px onto the 192 px lookout on screen three. Try both one-way tops with the 48 px Traveller. Keep the continuous bank at y256 visible below every landing. A miss takes you onto the low shortcut under the mirror.
- On screen four, follow longer flights across an opening in the trees. Stop pursuit before the sheltered hollow on screen five. Rest there and turn back at the sea cliff.
- Returning from the hollow, walk under the lookout to reach the lower shelf and double back for the view. Stay low for a direct walk home.

## Landmarks

The crook curls out over the brass mirror. Its tip points to a line of dark treetops cutting through the fog like teeth. Coming home from the bright ocean, look for a second patch of sea reflected in the glass.

## Audio

Crossfade town music into a slow loop of plucked strings and airy flute. Reverse at the town gate. Loop through the cliff turn. Let surf swell towards the ocean and recede inland. A wing snap overhead releases a scatter of drops.

Reuse Glasswater grass steps below. Try a hollow wood knock on both shelves. In either direction, play the surface underfoot at push-off and a heavier contact on landing. Skip push-off on falls. On repeat hunts check that a crisp hit and a low hurt thump stay distinct through the shower.

## Art inventory

Estimate 23 unique pieces for screen three, with 4 reuse candidates, 5 adaptations and 14 new pieces. Count repeated placements once.

- 7 distant layers. Add sky, ocean, two headlands and pine silhouettes. Adapt fern-pools mist.lua and glitter.lua. Drift fog over twenty seconds.
- 7 tree pieces. Add trunk, crook, crown, lookout and lichen. Reuse moss.lua and drips.lua. Stagger drops every three to six seconds.
- 4 light pieces. Add brass mount, mirror and glint. Adapt rays.lua.
- 5 bank pieces. Add violets. Adapt bank.lua and roots.lua. Reuse grass.lua and fern.lua.

## Review

Can you spot the mirror from the bank on the way home?

## Environment commission

On 30 December 2026 the owner approved the painting in `drying-canopy-concept.1`
for the first environment pass. Use the [registered target](../../art/targets/drying-canopy-v1.png)
for view 3 of 5 at camera X 1280. A hooked limb around a brass mirror with a distant break in the fog must remain legible
at 640 × 360. Keep the 48 px Traveller clear at y256.
The movement sketch is a scale guide. Scene approval, the full route,
encounters, audio and game integration remain separate.

Visual target: drying-canopy-v1

### Walkable assembly · 01

The [assembly](../../art/scenes/drying-canopy/README.md) covers 5 screens
and 3,200 px. The [layout](../../art/scenes/drying-canopy/scene.json) uses
20 environment drawings in 126 placements. Compare the painting
at camera X 1280. This pass uses 4 new drawings or
adaptations and 16 sources already available, including the first landmark.
The [walk](walk.json) uses the Traveller alone. Review the private revision
`drying-canopy-walk.1` before connecting the route.

For the current pass, use the [route record](../world-map/hunts.json)
for collision. The continuous bank sits at y256. The 2 one-way
tops align with the 16 px terrain grid. The concept dimensions and inventory
above record the earlier proposal. Keep encounters and sound deferred.
The map link is a proposed approach. The exported room has no live exits.

**Review question**  Can you pick out the first root through the fog and climb to the pilots’ mirror?

### Motion review · 02

Open `drying-canopy-walk.2` on the private desk. **Replay motion** returns to
view 3 at time zero. Watch the mist shift behind the mirror for twenty seconds. Look under the crook for falling dew.

This [revision](../../art/scenes/drying-canopy/README.md) uses 20 drawings in
127 placements, of which 31 move or change appearance. The terrain
and route remain as in 01. Encounters and sound stay deferred.

**Review question**  Does the light in the mirror still lead your eye through the shifting fog?

### Platform review · 03

The current [scene](../../art/scenes/drying-canopy/README.md) adds 11 one-way
platforms to the original 2, for 13 across 5 screens. All are reachable
from both directions. The [route](../world-map/hunts.json) keeps a clear
path along the bank at y256. Use the roots on either side to reach the mirror. Cross the new landings towards the sea cliff.

Open `drying-canopy-walk.3` on the private desk. **Guided walk**
visits the raised paths on the way out and returns below. **Ledges**
shows the collision tops. The original scenery and animation remain in
place. The current [walk settings](walk.json) supersede earlier layout notes.

**Review question**  Can you reach the mirror from either direction without walking past it?
