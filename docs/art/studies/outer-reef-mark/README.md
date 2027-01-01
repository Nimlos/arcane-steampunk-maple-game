# Outer Reef fan coral

The [Outer Reef painting](../../../production/outer-reef/concept-01.png)
guides the curved red branches and pale lace. The 318 × 252 transparent
still extends the palette locally with nine coral shades.

Place the root at local (56, 250) behind the limestone on the left of the
Red fan view. A top edge at y6 brings the last painted row to y256. Keep
the coral fixed and the lower right clear for the departing ferry.

Render from the worktree root with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/outer-reef-mark/mark.lua
```
