# Fossil reef shelf

Place the upper left corner of this 128 × 34 still at the left end of
the landing. The walkable edge spans local x 0–127 on row 0. Keep the
Traveller’s soles one row above it.

The [Outer Reef painting](../../../production/outer-reef/concept-01.png)
guides the pale broken lip and branching coral. The ammonite and coral
stay fixed below the lip. The local limestone and coral colours match the
[reef floor](../reef-strand-mark/mark.png).

Render from the worktree root with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/reef-ledge-mark/mark.lua
```
