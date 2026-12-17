# Character · Active Effects

![Active Effects panel](effects.png)

Draw this 456 × 284 plate at (92, 38) on the dimmed 640 × 360 Character
screen. The stepped corners, brass leaves and deep plum field match the
[hand equipment panel](../character-hands/). Rules above and below the
list stay fixed as it scrolls. Draw labels, icons, rows, focus and the
scrollbar separately.

| Overlay | Local x, inclusive | Local y, inclusive |
|---|---|---|
| Heading | 46–409 | 12–37 |
| Four 422 × 45 rows | 16–437 | 48–92, 97–141, 146–190, 195–239 |
| Scrollbar with a two-pixel gap after the rows | 440–443 | 48–239 |
| Controls | 40–415 | 250–271 |

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-effects/effects.lua
```
