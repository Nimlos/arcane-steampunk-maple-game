# Split Lagoon

The [approved painting](../../../production/split-lagoon/concept-01.png)
places the gold reef on the left and the violet reef on the right. The
transparent 588 × 245 still sits behind the landings. Align its bottom
centre (294, 245) with (320, 256) in the fourth view.

Keep the shell drums at local (166, 45) and (421, 58) fixed. The upper rope
runs from (182, 45) to (405, 58). Leave the open channel under the sag
clear for moving water. The bridge is scenery.

Render the study from the worktree root with the shared Pixelaite runner.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/split-lagoon-mark/mark.lua
```
