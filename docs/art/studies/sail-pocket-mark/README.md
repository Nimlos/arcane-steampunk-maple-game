# Sailcloth Pocket

This 432 × 254 study follows the [approved wing](../../targets/sail-pocket-v1.png).
Place the top at screen row 3 for a floor at 256. The oak feet end on local
row 252. Draw the route, grass and Traveller in front. The post centres
are x32, x118 and x313. The upper brass eyes sit at (175, 56), (285, 33)
and (424, 15). Keep the rigging fixed for the wind pass.

The local palette adds backlit cloth, hemp and brass. From the worktree root
render the still with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/sail-pocket-mark/mark.lua
```
