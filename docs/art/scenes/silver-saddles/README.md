# The silver saddles

Compare [the scene](scene.json) at camera x 0 with the [approved painting](../../targets/silver-saddles-v1.png).
The 640 × 360 view travels over 2,560 px. There are 110 placements from 21 drawings and 11 one-way tops.

| Camera x | Outbound and return landmarks |
| --- | --- |
| 0 | The brass wheel centres on (137, 133). Take the first timber step at x480 below the sail tips. Follow the rope home. |
| 640 | Climb to the 192 px deck at y128 above the skiff. Two grassy ledges lead down to the drying frames. |
| 1280 | Three 144 px drying frames rise to y208, y160 and y208. Both 32 px gaps expose the turf. |
| 1920 | Cross three grassy rocks below the lighthouse. The last rock ends 176 px before the turn at the far edge. |

The [route geometry](../../../production/world-map/hunts.json) sets feet at y256 on row 6 of the bluff. The [brief](../../../production/silver-saddles/brief.md) sketches y258 and a 32 px climb. The path here stays level and the rising plume line suggests the crest.

The Glasswater sky scrolls at 5% and the clouds at 13%. The fixed sea sits behind two ranks of cliffs at 20% and 46%. The beacon shares the nearer cliff's scroll. The skiff moves at 63%, the rear plumes at 87% and the foreground ferns at 107%. The wheel, mast, frames and bluff travel with the ground.

The wheel advances one spoke clockwise every two seconds around the fixed axle. A glint follows each passing brass stud at upper left. A smaller reflection crosses the reservoir glass every six seconds. The grass sweeps right in two seconds, with a stagger between the two ranks. The sail, flowers and sea glitter keep their 2.4-second loops.

The skiff drifts 25 px either side of its mooring over 28 seconds, bobbing one or two pixels with each swell. Two cloud layers take turns drifting right at 5 px per second, overlapping for two seconds every half minute.

## Review

From the worktree root, generate a standalone viewer with the shared art environment.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/scene.py docs/art/scenes/silver-saddles/scene.json --html "$out/scene.html" --png "$out/home.png"
```

Check the wheel and both sail tips at the opening. Try two 48 px jumps and a final 32 px rise to the high deck, then walk home on the level turf beneath it. Pan right to see whether the break in the grass signals the turn while the lighthouse is still on the right.
