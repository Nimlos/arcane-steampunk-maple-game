# Last Grain hourglass

Set [the 268 × 256 still](mark.png) behind the Traveller with the brass
foot on local floor y256. Leave the canyon visible through both bulbs
as in the [painting](../../../production/last-grain/concept-01.png).

Animate bright grains over the broken amber thread at local x134,
rows 120–160. The dune crest is at (134, 161). Keep the frame fixed.

[The source](mark.lua) extends the shared palette locally. Render from
the worktree root.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/last-grain-mark/mark.lua
```
