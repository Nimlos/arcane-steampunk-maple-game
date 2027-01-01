# Outer Reef buoy

The [Outer Reef painting](../../../production/outer-reef/concept-01.png)
guides this 166 × 184 transparent study. Place it above the reef behind
the route. The waterline, kelp and chain travel with the cage in one
still. Use a short vertical bob and overlap the last link with the reef.

| Detail | Local pixel |
| --- | --- |
| Upper eye | 104, 8 |
| Glass centre, radius 52 | 104, 79 |
| Centre brass stud | 108, 79 |
| Lower swivel | 99, 137 |
| Last link | 66, 177 |

Render from the worktree root with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/reef-buoy-mark/mark.lua
```
