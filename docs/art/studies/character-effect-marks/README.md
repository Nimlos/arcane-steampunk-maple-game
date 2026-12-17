# Character 03 · Active Effects

![Winged upward buff arrow and jagged downward debuff arrow](marks.png)

Use one badge alongside the effect icon and label. Direction and silhouette
distinguish the two states in greyscale. The mint and coral highlights use
the [UI guide](../../../ui/style-guide.md) samples. Colours are local to this study.

The transparent 48 × 24 strip contains two static 24 × 24 cells. Rectangles
use zero-based x, y, width and height in pixels.

| Frame | Tag | Rectangle |
|---|---|---|
| 1 | buff | 0, 0, 24, 24 |
| 2 | debuff | 24, 0, 24, 24 |

Rebuild from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-effect-marks/marks.lua
```
