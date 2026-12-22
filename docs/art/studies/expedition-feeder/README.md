# Orchard feeder and return cargo

[Pixelaite source](feeder.lua) · [Transparent sheet](feeder.png) ·
[Hollow Sluice](../../scenes/expedition-sluice/) ·
[Against the Flow](../../../production/caelbridge-expedition/against-the-flow-v1.md)

The 288 × 64 px strip uses six 48 × 64 cells. The wheel's foot sits
at (24,64). Read from left to right.

| Cell | Use |
| --- | --- |
| 1–2 | Open wheel and latched wheel. The wheel turns and a locking pin rises. |
| 3 | Brass shutter with a leaf on the west spillway. |
| 4 | Leaf and waves, each cropped to 24 × 24. The choice panel repeats both symbols. |
| 5 | A brass-sleeved basket filled with water flasks at Central Station. |
| 6 | A clean-water barrel. A pair stands beside the pier steward. |

The wheel stands at world x1158. Attach the badges and shutter to the
half-speed spillway layer. The gate hides the western half of that layer
and the orchard's violet current. The river continues to flow. Place the
cargo only after the report. These props never change the collision map.

From a worktree under `.worktrees/`, render the study with the main
checkout's environment.

```sh
../../.venv/bin/python tools/art/art.py study docs/art/studies/expedition-feeder/feeder.lua
```

Check the high ledge and far arch at 640 × 360. Leave space above the
leaf for the Watch prompt. At the arch the player should be able to
operate the mechanism from either the wheel or the centre of the arch.
