# Blue Nave light shaft

Place this 180 × 256 transparent study at (278, 0) in the Light shaft
view. The core enters at local (154, 0) and meets the turquoise seam
at (90, 255), one pixel above the floor boundary. Keep the beam behind
the Traveller and ledges. Draw it over the snow so the seam stays visible.

The [painting](../../../production/blue-nave/concept-01.png) guides the
milky light and thin reflection. Hold the dust and shaft still together.
The scene can vary their shared opacity gently. The light colours extend
the palette locally.

Render from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/nave-light-mark/mark.lua
```
