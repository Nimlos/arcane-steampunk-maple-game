# Reef strand

Shared ground for the reef views. The [Outer Reef painting](../../../production/outer-reef/concept-01.png)
guides the pale cap, eroded arches and staghorn coral on low shelves.

Place the transparent 640 × 118 still at y248 and repeat every 640 pixels
horizontally. The first solid row at local y8 carries the player at y256.
Leave the sea visible through the arches. The lower shelves are decoration.
Keep the stone and coral still as the water moves behind them.

Render from a worktree with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/reef-strand-mark/mark.lua
```
