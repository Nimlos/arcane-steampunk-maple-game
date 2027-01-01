# Grass above the spray · Fallen tree

[Study](log.png) for [N08/B/H5](../../../production/silver-grass/brief.md),
based on [concept 01](../../../production/silver-grass/concept-01.png).
The [Pixelaite source](log.lua) follows the grain around two old knots.
Violets grow over the hollow left root, opposite a pale split stump.

Draw once at (1984, 176), or (64, 176) in view 4, behind the Traveller
and the turf edge. Use the static 384 × 82 px layer at 1× and 100% scroll.
The full top row meets the upper route. Both roots reach row 80 at world
y256. Columns 99 through 302 leave rows 24–79 clear for the lower route.

Regenerate from a worktree under `.worktrees/`.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" \
  ../../.venv/bin/python tools/art/art.py --root "$PWD" study docs/art/studies/silver-grass-log/log.lua
```
