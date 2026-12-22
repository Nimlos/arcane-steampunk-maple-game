# Hollow Sluice · playable study

[Scene](scene.json) · [Approved landscape](../../targets/hollow-sluice-v1.png) ·
[River ram](../../studies/sluice-river-ram/) ·
[Map](../../../../data/routes/caelbridge/sluice.json) ·
[Playtest](../../../production/caelbridge-expedition/playtest.md)

Run `make sluice` to try the crossing. Press V to compare the collision
layout at the same point in the run. The offline scene draws the landscape
alone. The game places the traveller, ram, exit and HUD, with the bottom
strip starting on row 306. The playable composition and ram sprite are
ready for review.

| Layer | Scroll | What to watch |
| --- | --- | --- |
| Morning sky, sunlight and distant hills | Fixed sky and light, hills at 25% | The sun sits at (179,31), above the broken channel. |
| Lake and violet current | 50% | Both 16-frame loops start at y100. The orchard shares these textures. Each hunt freezes its clock when the traveller leaves. |
| Feeder channel | 40% | The last pier slips behind the iris, leaving a clear view of the wetland. |
| Broken iris and spillways | 50% | The iris centre moves from x528 to x368 to x208 at the three camera stops. Violet beads rise against falling water. The 12-frame loop repeats every 1.2 seconds. |
| Iris escapement | 50% | The sun gear turns on the axle at (528,23) above the iris. Its 48 frames repeat every 4.8 seconds. |
| West and east mist | 50% | Spray rises from (378,199) and (656,199) behind the causeway. Both plumes loop every four seconds, with the east plume 1.9 seconds ahead. |
| Causeway | 100% | The two 96 px ledges start at (256,208) and (384,160). Brass diamonds beneath the continuous floor mark x496 and x784. |
| Willows and lilies | 100% | Leaves frame the entrance and lookout. Lilies sit just above the HUD. |

At the west entrance, try climbing both ledges. Watch the ram turn from
above, then step off the right edge to approach the first diamond. In the
middle view, check whether you can read the direction of the horns against
the lake. The foam ends above the 48 px band behind the traveller. At the
east end, the lit arch marks the turnaround. The only exit is back to the
orchard at x48.

The art uses the shared palette and local study tints. The ram remains a
natural animal. The violet current belongs to the water. The diamonds mark jumps.
During [Against the Flow](../../../production/caelbridge-expedition/against-the-flow-v1.md),
tap Up on the high ledge and again at the wheel by the lookout.
The [gate and badges](../../studies/expedition-feeder/) are runtime props.
The lookout stays a turnaround in every state.
