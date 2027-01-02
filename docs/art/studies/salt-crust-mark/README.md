# Still Launch salt crust

Repeat this opaque 640 × 104 px strip every 640 px along the lower path,
starting at (0, 256). Row 0 is the first pixel below the Traveller’s soles.
The cutaway fills the view through row 359. Keep the terrain still and
scroll it with the player’s ground.

The [painting](../../targets/still-launch-v1.png) guides the cracked ivory
plates, rose sediment and three pockets of salt crystals. The extra colours
are local to this study.

From a worktree under `.worktrees/`, rebuild with

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/salt-crust-mark/mark.lua
```
