# Night Skate ice

Repeat the 640 × 128 overlay every 640 world pixels at y232, above
[the reflected aurora](../night-skate-mark/README.md) and behind the
Traveller. The level highlight on local row 24 marks the floor at y256.
Two white skate cuts sweep below it across the lake. The translucent
facets let the green light show through as the ice scrolls.

The [painting](../../targets/night-skate-v1.png) guides the turn.
Render from a worktree under `.worktrees/` with the main checkout’s Pixelaite.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/skate-ice-mark/mark.lua
```
