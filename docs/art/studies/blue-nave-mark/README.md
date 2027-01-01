# The Blue Nave

The pressure folds in the [approved painting](../../targets/blue-nave-v1.png)
rise past the top of this opaque 640 × 360 study. Keep the arches still,
repeat every 640 px and scroll at 13% of camera travel. At the Light shaft
view (camera x1920), align the tile to the upper left of the screen.
The separate beam can cross the quiet opening from (432, 0) to (368, 256).
Cover the dark backing below row 255 with the ice floor.

The cobalt to frost ramp is local to this study. Render from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/blue-nave-mark/mark.lua
```
