# Heavy Strike · pressure study

Two brass catches draw together around the dipping fist. The last pose
trails the wrist into the uppercut. A hit splits the violet band upward
around the target's flash. A miss leaves the rising arm alone.

The [source](pressure.lua) uses the study colours from the
[Traveller](../first-crossing-motion/traveller.lua) and
[Heavy Aether](../../motion/play/heavy.lua).
The [strip](pressure.png) has ten 48 × 32 cells, facing right. Cell centre
(24, 16) sits on the knuckles for the charge and the monster centre for
the break. [heavy.go](heavy.go) returns the top-left offset from the
anchor for each phase. Mirror around that anchor for a left swing.

| Swing ticks at 60 Hz | Cells, one-based | Anchor | Ticks per cell |
| --- | --- | --- | --- |
| 0–7 | 1–6 | Moving feet of the Traveller | 2, 1, 1, 2, 1, 1 |
| 8–17 on a hit | 7–10 | Monster centre recorded at contact, including a defeat | 3, 2, 3, 2 |

Draw one cel over the actors with normal source-over blending, scaled
by personal effects opacity. Draw the stock flash last at full opacity.
Keep the contact point fixed as the monster recoils. The added art clears
on tick 18. The stock flash ends on tick 20. The next fresh press can
start a swing on tick 24 after a hit or tick 21 after a miss.

To compare at 640 × 360, walk toward a stationary ordinary Dewclaw from
76 px and 77 px between centres. Press the skill as movement starts.
With the current tuning the first approach lands by half a pixel on
tick 8. The second misses, even as the Traveller continues forward.
At 0% effects only the first should show a flash.

Rebuild and test from a worktree under `.worktrees/`.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/strike-pressure/pressure.lua
go test ./docs/art/studies/strike-pressure
```
