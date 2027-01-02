# Night Skate sky and basin

Place this opaque 640 × 360 study at (0, 0) in screen coordinates. Keep the
folds of green light and their reflection fixed to the camera. The two
highest summits sit near (230, 171) and (281, 171). The far shore ends at
row 219 and the frozen lake fills the remaining rows. Lay the playable
ice and skate traces over it from y256.

The [approved painting](../../targets/night-skate-v1.png) guides the sweep
of the aurora. Each control point in `mark.lua` sets the position, strength
and height of the light at a bend. The study extends the palette locally.

Render from the worktree root with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/night-skate-mark/mark.lua
```
