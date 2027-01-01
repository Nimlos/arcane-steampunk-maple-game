# Above the Mirrors

The right-hand pilots’ mirror follows the [approved view](../../targets/mirror-flight-v1.png).
Place this 254 × 235 transparent study at y21 for a y256 deck. The wheel
hubs are at (61, 218) and (179, 215). The wing shares the swivel at
(155, 130). Reflect the smaller copy horizontally to face the larger one.

Aim the scene’s beam at local (51, 101), or (202, 101) on the reflected
copy before scaling. Keep the wheels fixed while the light moves. The
silver, reflected peaks and brass use local study colours.

From the worktree root, rebuild with Pixelaite.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/mirror-flight-mark/mark.lua
```
