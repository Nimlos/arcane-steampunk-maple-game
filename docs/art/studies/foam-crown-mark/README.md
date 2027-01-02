# Foam Crown

Play [Loop](mark.png) left to right at 200 ms per frame. The twelve
360 × 256 frames span 2.4 seconds. The fan starts at full height, draws
in around the stationary rainbow, then opens again as the jets rise.
The [painting](../../../production/foam-crown/concept-01.png) guides the
silhouette and light. The extra colours stay local to [this study](mark.lua).

Place bottom centre (180, 256) on the path baseline. The vent at
(180, 231) and all pixels from row 189 down stay fixed. The scene
can add moving droplets around the fan.

Render from the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/foam-crown-mark/mark.lua
```
