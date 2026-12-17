# Character · Hand equipment panel

![Hand equipment panel](hands.png)

Draw this 416 × 284 plate at (112, 38) on the dimmed 640 × 360 Character
screen. The clipped corners are transparent. Both hands share one panel.
Draw the rows, slot frames, symbols, text and focus separately.

| Overlay | Screen x, inclusive | Screen y, inclusive |
|---|---|---|
| Heading | 205–435 | 50–71 |
| Equipped pair | 132–508 | 76–94 |
| Three 382 × 50 rows | 129–510 | 100–149, 155–204, 210–259 |
| Preview | 132–508 | 267–285 |
| Controls | 143–497 | 291–309 |

The [slot frame review](../../../production/character/review/character-120-slot-frames.html)
supplies the plum field #130F24, raised band #19132C, tarnish #744638
and brass glint #E3AA5B. The [slot frames](../character-slot/) supply
#B67E46 brass and #402941 for the fine rules. The outer shadow is #0B0818.
Focus gold remains available for the active slot.

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-hands/hands.lua
```
