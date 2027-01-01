# Tide Glass reef

Place [the study](mark.png) at (0, 256) and repeat every 640 pixels
along the walkway. The top rail is local row 0. The water fills the
entire 640 × 112 cutaway, with the final eight rows below the screen.

The [painting](../../../production/tide-glass/concept-01.png) guides the
two fluted clams, red sea fans and light on the glass. The local palette
extends the world colours for this study. Keep bubbles near x 320 and
place glints along the panel clamps at x 30 + 80n, y 5.

Render [the source](mark.lua) from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/tide-glass-mark/mark.lua
```
