# The walk to the quay

[Station](scene.json) · [Plaza](../expedition-plaza/scene.json) ·
[Terminal](../expedition-terminal/) ·
[Playtest](../../../production/caelbridge-expedition/playtest.md)

Run `make caelbridge`. Both city views are 640 × 360 and keep the traveller’s
feet at row 272. The game adds the traveller, the exit markers and the HUD
at rows 306–359. Press V to check the original layout at the same position.

## Central Station

At x144, watch for the sky koi between the lamp and the dial. Walk past
the conductor at x272 and the trunk at x352. Only the sunlit arch at x576
takes you to the plaza. On the way back the traveller arrives at x528.

The sunset sits behind the koi. The concourse puts the gilt ribs and
lamps in front of it. The carriage begins at (−48,124) and the trunk at
(320,216). The sky koi passes behind the last pier before its tail clears
the right edge. Each pass takes 48 seconds. The 36 poses repeat every
3.6 seconds and the trunk repeats every 2.56 seconds. Each room keeps
its own time while active.

### Platform motion

Each of the five strips has its own artist session and Lua source.
The two approved stills remain the references for each strip’s rest pose.
The scene uses 100 ms frames. Frame numbers here start at zero.

| Source | Timing and placement |
| --- | --- |
| [Swifts](../../studies/caelbridge-swifts/swifts.lua) | Four staggered wingbeats over 24 frames. A crossing takes 12 seconds behind the koi and pillars. |
| [Carriage steam](../../studies/caelbridge-vapour/vapour.lua) | 48 frames behind the carriage. Check the roll by the step at frame 9. |
| [Conductor](../../studies/caelbridge-conductor/duty.lua) | 80 frames. The page turns around 16. In gameplay only an approach triggers the cap tip at 64. |
| [Mechanic](../../studies/caelbridge-mechanic/crank.lua) | 60 frames. Pulls on 10–15 and 28–33. The boots stay on the platform. |
| [Valve](../../studies/caelbridge-valve/valve.lua) | Same clock as the mechanic. Hub at (452,235), behind the gloves. Steam on 34–50. |

The conductor greets a grounded traveller within 96 px. Walk more than
116 px away to reset the greeting. Nearby, the conductor breathes and
blinks on frames 37–54. The stand-alone scene viewer cycles the entire
strip to show every pose.

The [station replay](../../../../internal/expedition/testdata/station.json)
checks the moving platform, then approaches and holds a conversation.
Compare `waiting` with `greeting`. The two captures `talk` and `hold`
should match exactly. Check that the mechanic moves again in `resume`.

## Founders’ Plaza

Look through the bridge from the recovery point at x320. The 720 px
backdrop has 80 px of spare width on the right. The street and fountain
sit in front of the crossing. The lighter screen behind the fruit seller
frames the traveller on arrival at x96.

The fountain’s 112 × 112 frame starts at (168,160). Watch the glints
travel over the jets and the cut crystal rise above the bowl. At the
transition from frame 12 to frame 1 the brass rim and flower urns
stay fixed. Each frame lasts 125 ms.

The market arch at x48 leads back to the station. Pass the lift at x528
to reach the arch with the koi pennant at x592. The two exits share blue
plates that turn gold in range. The lift is scenery. Press J or X
near the clerk to talk. The clerk stands behind the counter. The other
traders, courier and surveyor are independent background characters.

The [cast review](../../../production/caelbridge-expedition/cast-review-v2.md)
lists each character, attachment and independent source. At the station
check the mechanic's glove on the wheel. In the plaza check the gap
between the pennant and the lit arrow below it.

## Review

The [city replay](../../../../internal/expedition/testdata/city.json)
waits a full crossing at the train before visiting the quay and returning.
Use the capture driver with `ARCANE_EXPEDITION=caelbridge`. Compare
`arrival` with `loop` for the koi, then check the silhouette at
`stairs`, `fountain`, `recovery` and `lift`. Check the gold prompts at
`sunlit`, `pennant` and `market`.
