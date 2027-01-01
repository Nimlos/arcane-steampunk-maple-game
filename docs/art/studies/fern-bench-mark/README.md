# Old Fern Bench

Three curls rise over a broken basalt face in the [approved painting](../../targets/fern-bench-v1.png).
This transparent 530 × 239 study sits behind the playable ledges and the
Traveller. Place its top at y17 so the white roots end just above the path
at y256. The oldest fern rises from local (403, 146) and curls around
(282, 94). Keep those points fixed when adding glints to the leaf tips.
The stone, leaf and root colours extend the palette locally.

Render from the worktree root with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/fern-bench-mark/mark.lua
```
