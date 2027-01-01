# The Spillways

A 460 × 238 transparent landmark for [the fourth view](../../targets/spillways-v1.png).
Place the top at y18 for the first row of runoff below the image at y256.
The brass brackets, shell ribs and purple gauges stay fixed behind the route.
The study extends the shared palette locally.

Use these local pixels for falling drops just outside the jade sheets.
The final stream and bracket continue behind the ground.

| Cup | Release | End | Splash centre |
| --- | --- | --- | --- |
| Upper | 286, 39 | 278, 78 | 289, 79 |
| Middle | 162, 112 | 154, 154 | 165, 155 |
| Lower | 38, 189 | 30, 237 | 41, 237 |

Render from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/spillways-mark/mark.lua
```
