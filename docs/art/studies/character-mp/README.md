# Character 03 · Mana vessel

[Pixelaite source](mp.lua) redraws the [approved #120 mana instrument](../../../production/character/review/character-120-vessels.html) at native size. The study keeps the sample colours local. The exposed return pipe and violet diamonds distinguish MP from HP. Labels and numbers sit outside this strip.

![Six mana vessel components](mp.png)

The 360 × 60 strip contains six 60 × 60 frames. Coordinates start at the upper left of each frame. Use normal alpha compositing and nearest-neighbour sampling.

| Frame | Part | Placement |
| --- | --- | --- |
| 1 | Housing, empty glass and scale | Fixed |
| 2 | Full mana disc | Fixed, show rows from the level down |
| 3 | Glass reflections and diamond clasps | Fixed, over liquid |
| 4 | Brass pointer | Move the tip at (30, 30) to (50, level) |
| 5 | Curved surface | Centre (30, 30) on (30, level) |
| 6 | Bubble | Centre (30, 30) within the liquid |

Use `level = round(48 − 36 × ratio)` for a ratio from 0 to 1. Draw frames 1, 2, 6, 5, 3 and 4 in that order. Clip the bubbles and surface to the disc in frame 2. At partial levels, fit the 36 × 5 surface to the chord of the radius 18 circle at the level. Skip the surface at both endpoints. At zero also skip the liquid and bubbles. Keep the pointer visible throughout.

For motion, the reference lifts each bubble over 34 pixels in roughly eight seconds. Hide it as it reaches the surface. Freeze bubble motion for reduced motion while the reading continues to update.

Render from the study worktree root.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-mp/mp.lua
```
