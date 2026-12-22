# Bellfruit Orchard · playable study

[Scene](scene.json) · [Approved landscape](../../targets/bellfruit-orchard-v1.png) ·
[Dormouse and fruit](../../studies/bellfruit-dormouse/) ·
[Playtest](../../../production/caelbridge-expedition/playtest.md)

The offline scene and the playable route share the same layer order and world
coordinates. The offline preview shows the landscape. The game places the
actors, exit markers and HUD using the simulation and clips the landscape at
row 306. The composition is ready for owner review. The landscape and animal
concept approvals are separate from acceptance of this playable assembly.

| Layers | Horizontal scroll | Timing and landmarks |
| --- | --- | --- |
| Glasswater sky and sunlight | Fixed | Sun at (179,31). Light uses the existing morning tint with stepped transparency. |
| Distant banks | 25% | The 800 px strip reaches the far stop at X640. |
| Water, violet current and flooded groves | 50% | Water starts at y100. The two 16-frame strips advance together every 125 ms. The atmospheric colours of the islets are local to the study. |
| Tree, door and ladder | 100% | The high bough meets the shelf at (736,128). The ladder at x816 and root door at x1168 are scenery. The active exit is x1232. |
| Boughs and moths | 100% | Three sprigs sway on a 4.8 s loop with offsets of 0, 1.7 and 3.1 s. The moths feed at (99,27) and (1111,187) every 6 s, 2.7 s apart. |
| Petals, reeds and pollen | 100% | Six staggered copies of a 4.8 s blossom loop and two 4 s reed loops sit behind the bank. Scene time pauses outside the orchard. |
| Bank and fruit | 100% | The five shelf lips follow the [route map](../../../../data/routes/caelbridge/orchard.json). The fruit sits on row 255. The violet forks use the shared palette. Magenta remains a separate colour proposal. |
| Sap | 100% | Violet sap rises from the two splits at (436,252) and (517,252). The core leads the rind by 1.6 s on a 4 s loop. |

All three new strips advance every 100 ms. The full scene repeats after 24 s.

At the west entrance, watch for the first shelf above the safe approach.
At the middle stop, compare the dormice against the forked and bitten fruit.
At the east stop, check that the traveller can spot the exit beyond the root
door. Press V in the game to compare the original collision layout on the
same run. The two strips share the ordinary and tough pose clocks with the
Dewclaws. Species selection uses the patrol name. The ram is a draft.
