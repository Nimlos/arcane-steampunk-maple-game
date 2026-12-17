# Skills 03 · Actions

![The six jobs in Skills preview order](actions.png)

This study proposes a local palette for Skills and HUD review. The brass
and cool steel follow [Character](../character-icons/). Each job has four
illustrations, with a related silhouette for each recurring ability. For
example, the ward shields carry a different crest for each job.

Use the transparent 576 × 24 strip over dark indigo. The cream highlights
lose contrast on a pale backing. Crop a 24 × 24 cell at x = 24 × index,
y = 0. Keep the circular rim, focus and binding states in the interface.
Indices follow [Skills 03](../../../ui/previews/skills-03.html).

| Job | First | Second | Third | Passive |
| --- | --- | --- | --- | --- |
| Beginner | 0 Palm Wave | 1 Heavy Strike | 2 Second Wind | 3 Trail Sense |
| Vanguard | 4 Aether Guard | 5 Vault Step | 6 Rally | 7 Steady Heart |
| Lancer | 8 Lance Ward | 9 Sky Step | 10 Rallying Call | 11 Firm Stance |
| Holy Knight | 12 Halo Ward | 13 Light Step | 14 Sanctuary | 15 Devotion |
| Dawnwarden | 16 Dawn Guard | 17 Daybreak | 18 Radiance | 19 First Light |
| Sun Marshal | 20 Solar Ward | 21 Flare Step | 22 Sun Chorus | 23 Bright Heart |

Render from the worktree root with

```sh
PIXELAITE_PX=$(realpath ../../tools/pixelaite/px/px.lua) \
  ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/skills-03-actions/actions.lua
```
