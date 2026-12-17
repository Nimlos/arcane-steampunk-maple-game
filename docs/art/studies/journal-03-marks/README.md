# Journal 03 · Quest marks

![Twelve quest marks at native size](marks.png)

Original static Pixelaite drawings for [Journal 03](../../../ui/previews/journal-03.html)
and [HUD 06](../../../ui/previews/hud-06.html). The local palette borrows from
[Character equipment and insignia](../character-icons/) and awaits approval for these screens.

Crop each 20 × 20 cell at (20 × index, 0) in the transparent 240 × 20 strip.
Align (10, 10) to the slot centre on whole pixels. Draw with normal alpha
over the panel, keeping focus, labels and objective counts separate.

| Index | Use |
| --- | --- |
| 0–2 | Tracked slots 1–3 in both screens |
| 3 | Empty slot |
| 4 | Active quest scroll |
| 5 | Available quest |
| 6 | Completed quest |
| 7 | Location pin |
| 8 | Quest giver |
| 9 | Untrack |
| 10 | Abandon |
| 11 | Region map |

Render from the worktree root.

```sh
PIXELAITE_PX=$(realpath ../../tools/pixelaite/px/px.lua) ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/journal-03-marks/marks.lua
```
