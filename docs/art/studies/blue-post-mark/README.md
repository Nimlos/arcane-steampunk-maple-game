# Blue Post · Red knot

The 420 × 256 transparent [study](mark.png) places the [painted bottle](../../../production/blue-post/concept-01.png)
inside a wall of broken blue ice. Place local x295 at the right edge of the Red knot
view and align the base to the path at y256. The last 125 columns come into
view as the camera pans right. Draw the walkable shelves, path
and Traveller in front. Keep the ice and message still together.

The red knot centres on local (196, 138). A moving glint can follow the
glass shoulder from (187, 80) to (201, 65). Keep the branching crack at
(187, 102) fixed. The colour ramps in [mark.lua](mark.lua) are local to
this study.

From a worktree root, render with the shared Pixelaite checkout.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/blue-post-mark/mark.lua
```
