# Map 01 · Glasswater region

![Glasswater region](region.png)

Original Pixelaite study for the [Map 01 preview](../../../ui/previews/map-01.html).
Caelbridge looks across the sound toward the reed beds. A brass launch crosses
between the piers below the hanging islands. Geography is illustrative.
The proposed colours live in the source under the `rm_` prefix.

Place the entire 468 × 268 image at (10, 40) in the 640 × 360 frame. Draw
routes, markers, text and clipping separately. Local marker centres are
Caelbridge (61, 166), Koi Ferry Terminal (160, 126), Glasswater Landing
(344, 147) and Reedbank Trail (416, 88).

Render from the worktree root with

```sh
PIXELAITE_PX=$(realpath ../../tools/pixelaite/px/px.lua) ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/map-01-region/region.lua
```
