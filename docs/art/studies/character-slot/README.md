# Character 03 · Equipment frame

![Equipment frame](slot.png) ![Hand picker frame](picker.png)

Each strip has two native cells, ordinary on the left and focused on the
right. Coordinates start at the top left of each cell. Draw one unscaled
[28 × 28 symbol](../character-icons/) at the indicated offset, then add
rarity and text separately. The picker leaves its extra pixel at right
and bottom, matching the [Caelbridge review](../../../production/character/review/character-120-caelbridge.html).

| Strip | Cell | Focus origin | Symbol offset |
|---|---|---|---|
| slot.png | 38 × 38 | (38, 0) | (5, 5) |
| picker.png | 35 × 35 | (35, 0) | (3, 3) |

The two sizes use identical stepped corners with transparent cutouts.
Focus joins the outer two pixels into one gold band. The original empty plus
loses contrast on the focused fill. The [comparison](../../../production/character/review/character-120-slot-frames.html)
uses the approved lighter tint for that symbol alone, using #A1CBEC on violet and
#FFEDAA on plum. The underlying shape and source colours stay intact.

## Local study colours

The [interface guide](../../../ui/style-guide.md) supplies the focus gold
and plum. The remaining colours come from the Caelbridge frame. The owner approved
[Character palette A](../../style-guide.md#character-03-palette-a) on 17 December 2026.

| Layer from outside in | Ordinary | Focused |
|---|---|---|
| Rim | #B67E46 | #FFE192 |
| Bevel | #17132B | #FFDA87 |
| Inner lip | #402941 | #6C4732 |
| Fill | #19142E | #49304B |

Render from the worktree root with

```sh
for sheet in slot picker; do
  ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study "docs/art/studies/character-slot/$sheet.lua"
done
```
