# Whale Stair fossil

Place this transparent 640 × 256 study at (0, 0) in the 640 × 360 view.
The [painting](../../../production/whale-stair/concept-01.png) guides the
sweep of the ribs, warm ivory, gold lichen and snow on the vertebrae.

Keep the bones fixed over the inlet. Both nearest ribs reach row 255.
Break the water around the receding contacts at (181, 218), (257, 211),
(309, 209), (344, 202), (365, 199) and (385, 197). The right bank should
meet the underside of the spine from (363, 135) to (639, 61). The scene
supplies the shore, reflections and playable steps.

Render from the worktree root with the study palette local to this file.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/whale-stair-mark/mark.lua
```
