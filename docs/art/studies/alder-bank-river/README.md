# Alder Bank river

The turquoise current follows the alder in [concept 01](../../../production/alder-bank/concept-01.png).
Small crests break between the five corks and fade into spray past the branch.

Draw one 562 × 62 frame with normal alpha over the corks at world (786, 68),
or (146, 68) at camera x640. The strip runs left to right for 12 frames
at 200 ms each, matching the Fern Pools wakes. The colours are local to this study.

Rebuild from the worktree root with

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" \
  ../../.venv/bin/python tools/art/art.py study docs/art/studies/alder-bank-river/river.lua
```
