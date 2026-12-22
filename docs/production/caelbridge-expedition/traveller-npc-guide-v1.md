# Drawing the people of Caelbridge beside the Traveller

The owner approved the station conductor as the NPC reference on
21 December 2026. Use the project-wide [Human NPCs guide](../../art/style-guide.md#human-npcs)
for new characters and revisions. The [cast review](cast-review-v3.md) shows
how to check the 18 Caelbridge characters at their [scene anchors](cast-review-v2.md).

## What changed

The earlier brief allowed 11–14 pixels for facial features. The
[Traveller study](../../art/studies/meridian-traveller/README.md) had already
reduced the whole head to eight pixels, raised the belt and narrowed the
boots. The first idle cell in the [game atlas](../../../internal/travellerframes/atlas.png)
matches the first cell of the [study strip](../../art/studies/first-crossing-motion/traveller.png).

Both conductors stand 51 pixels tall in their caps. The new conductor's eye
moved from rows 25–26 to 20, and his footprint narrowed from 23 pixels to
14 across both boots. His coat carries a lower belt at rows 39–40.

## Station comparison

The comparison build used the [approved PNG](../../art/studies/caelbridge-conductor/conductor.png)
in place of the original revision 2 sprite
in a temporary Go build overlay of the [station scene](../../art/scenes/expedition-station/scene.json).
The playtest now uses the approved file directly at (248, 208) with foot anchor (272, 272).

From a fresh Caelbridge start, advance one tick, hold Right for 37 ticks,
release for 24 and capture the platform. Walk six more ticks, release,
press J for one tick and release for one tick to capture dialogue. Compare
the two builds at each stop. The only changed pixels in both comparisons
were inside the previous conductor's bounds, x 256–285 and y 221–271.
