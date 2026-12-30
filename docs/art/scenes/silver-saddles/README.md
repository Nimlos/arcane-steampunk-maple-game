# The silver saddles

Compare [the scene](scene.json) at camera x 0 with the [approved painting](../../targets/silver-saddles-v1.png).
The 640 × 360 view travels over 2,560 px. There are 99 placements from 18 drawings.

| Camera x | Outbound and return landmarks |
| --- | --- |
| 0 | The brass wheel centres on (137, 133). Follow the forked sail out or the rope home. |
| 640 | The yellow skiff passes between two headlands behind the low grass. |
| 1280 | Three 144 px drying frames rise to y208, y160 and y208. Both 32 px gaps expose the turf. |
| 1920 | The lighthouse marks the break in the silver plumes. The final 160 px stay clear for the turn. |

The [route geometry](../../../production/world-map/hunts.json) sets feet at y256 on row 6 of the bluff. The [brief](../../../production/silver-saddles/brief.md) sketches y258 and a 32 px climb. The path here stays level and the rising plume line suggests the crest.

The Glasswater sky scrolls at 5% and the clouds at 13%. The fixed sea sits behind two ranks of cliffs at 20% and 46%. The beacon shares the nearer cliff's scroll. The skiff moves at 63%, the rear plumes at 87% and the foreground ferns at 107%. The wheel, mast, frames and bluff travel with the ground.

The sail, grass, flowers and glitter use staggered 12-frame strips at 200 ms per frame. The sweep takes 2.4 seconds. The wheel stays still.

## Review

From the worktree root, generate a standalone viewer with the shared art environment.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/scene.py docs/art/scenes/silver-saddles/scene.json --html "$out/scene.html" --png "$out/home.png"
```

Check the wheel and both sail tips at the opening. Pan right to see whether the break in the grass signals the turn while the lighthouse is still on the right.
