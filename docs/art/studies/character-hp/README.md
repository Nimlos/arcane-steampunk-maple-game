# Character 03 · Health vessel

Native Pixelaite redraw of the [approved health instrument](../../../production/character/review/character-120-vessels.html).
The ruby heart and paired leaves stay on the bezel even at zero health.
Study colours come from the reference drawing and are local to this file.

![Six transparent health vessel parts](hp.png)

The strip contains six 60 × 60 parts from left to right. Coordinates are local
to each part. Use normal source-over compositing and nearest-neighbour sampling.

| Frame | Part | Anchor |
| --- | --- | --- |
| 1 | Empty glass, brass housing and gauge | (30, 30) |
| 2 | Full liquid disc, also the clipping mask | (30, 30) |
| 3 | Reflections, leaves and heart | (30, 30) |
| 4 | Moving brass pointer | Tip at (30, 30) |
| 5 | Surface ellipse, 36 pixels wide | (30, 30) |
| 6 | Bubble | (30, 30) |

For a health ratio from 0 to 1, set `y = 48 - 36 × ratio`. Place frame 1,
then show frame 2 from row y down. Centre frame 5 at (30, y), scaling its
width to `2 × sqrt(324 - (y - 30)²)`. Clip the surface to the disc.
Omit the ellipse at either endpoint. Let occasional bubbles rise about
4–6 pixels per second inside the filled area below the surface. Freeze motion
for a still view. Hide all three liquid parts at zero. Finish with frame 3,
then place the pointer tip at (50, y). The panel supplies the label and value.

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-hp/hp.lua
```
