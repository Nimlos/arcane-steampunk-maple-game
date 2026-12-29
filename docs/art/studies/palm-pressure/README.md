# Palm Wave · pressure pulse

This playable study asks whether a hunter can see which Dewclaws a moving
sweep caught. The whole pulse opens on the damage check, then breaks apart
at that spot. Try brushing the far edge of a group and keep walking.
Which creatures will chase?

[Original Pixelaite drawings](pressure.lua) use the violet and gold ramp
from [First Crossing](../first-crossing-motion/palm-wave.lua). The cupped
hands follow the [combat poses](../../motion/play/combat.lua). The [strip](pressure.png)
packs 13 right-facing 80 × 52 cels in one row. Upload it once. Draw one
cel with ordinary source-over blending after the body and before the
confirmed hit flashes. Scale the overlay by personal effects intensity.
Keep the body and every hit flash visible at zero.

| Swing tick at 60 Hz | Cels, numbered from 1 | Foot anchor |
| --- | --- | --- |
| 0–7 | 1 twice, then 2–7 once each | Follow the Traveller. |
| 8 | 8, the full sweep on either a hit or miss | Save the Traveller’s world position after movement and the locked swing facing. |
| 9 | 9, the forward rim opens | Keep that position and facing. |
| 10–17 | 10–13 twice each | The wisps fade in place. |
| 18 onward | None | Leave recovery to the game. |

Place cel pixel (2,50) at the anchor and mirror around it for left.
On tick 8 the pressure spans x 0–75 and y −48 to −1 from the feet.
At ordinary Dewclaw height the farthest painted column falls to 70 on
tick 9. The [tests](palm_test.go) check the timing, the low rim against
current tuning and the retreat of the visible edge on every row.

Regenerate and test from a worktree under `.worktrees/`.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/palm-pressure/pressure.lua
go test ./docs/art/studies/palm-pressure
```
