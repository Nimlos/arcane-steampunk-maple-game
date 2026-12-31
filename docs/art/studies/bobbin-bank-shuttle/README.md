# Bobbin Bank shuttle

Place this 300 × 190 transparent study at (115, 51) on the first screen,
behind the Traveller and bank grass. The feet end at local row 188.
The [approved painting](../../targets/bobbin-bank-v1.png) guides the silhouette.
The study extends the shared palette locally for beaten copper, golden silk,
oak, green straps and violet light.

The rack supplies the free strand. Route it in screen coordinates from
(52, 168) through (72, 184), (95, 194), (111, 195) and (126, 191) to the
open lower eye at (150, 184). Both eyes have transparent centres.

| Detail | Local pixel | Screen pixel |
| --- | --- | --- |
| Lower eye | 35, 133 | 150, 184 |
| Upper eye | 262, 23 | 377, 74 |
| Lower brass glint | 29, 127 | 144, 178 |
| Upper brass glint | 256, 17 | 371, 68 |
| Violet curl | 188, 42 to 200, 44 | 303, 93 to 315, 95 |

Hold the shuttle still and animate light in the scene. From the worktree root,
render with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/bobbin-bank-shuttle/shuttle.lua
```
