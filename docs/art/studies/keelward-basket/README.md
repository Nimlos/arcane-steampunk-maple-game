# Keelward · The pie basket

[Visual target](../../targets/keelward-v1.png) · [Pixelaite source](basket.lua) · [Strip](basket.png)

Place the 48 × 176 cell at world (552, 64) with full camera scroll.
The hoist bolts onto the [bakehouse](../keelward-bakehouse/) at the snowy
eave. Its brass axle sits at (576, 77). Draw the rope and basket in front
of the [upper deck](../shipyard-shelves-gantry/) and behind the player.

Start `Pies` and the [child’s](../keelward-mitten/) `Mitten` together
with zero offset. Both loops run for eight seconds, with 80 horizontal
frames of 100 ms each. Frame numbers start at zero.

| Frames | Basket position |
| --- | --- |
| 0–14 | The base rests at y127, one row above the deck. |
| 15–39 | The reel pays out 108 pixels of cord. |
| 40–56 | The rim holds at y224 and the base at y235 while the mitten rises. |
| 57–76 | The basket returns to the hatch. |
| 77–79 | The reel stays still through the wrap as steam curls upward. |

The rim spans x563–589. At the child's highest reach, leave x588
clear at y218 between the handle and the mitten.
