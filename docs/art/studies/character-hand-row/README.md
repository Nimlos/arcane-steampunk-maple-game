# Hand equipment comparison row

![Ordinary and selected rows](row.png)

The 764 × 50 strip contains two 382 × 50 cells. Crop at (0, 0) for ordinary
or (382, 0) for selected. Draw at native size over the picker panel with
standard alpha blending. The first six scanlines at each corner leave
6, 4, 3, 2, 1 and 1 pixels transparent from the nearest side.

Place the [35 × 35 frames](../character-slot/) at (9, 7) and (48, 7).
Keep bright gold on the focused frame. Draw symbols, labels and equipment
status separately. The flat areas cover x 9–82, y 7–41 for icons and
x 97–367, y 7–42 for text, inclusive from each cell's top left.

The local palette uses the Caelbridge row fills and rims. Selected corners
pick up the brass of the ordinary icon frame.

| Layer | Ordinary | Selected |
|---|---|---|
| Fill | #211832 | #48283E |
| Rim | #423048 | #935744 |
| Bottom shade | #17132B | #311D32 |
| Top lip | — | #65364A |
| Corner caps | — | #B67E46 |

## Verification

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-hand-row/row.lua
```

Check the strip at 1×. Both cells should have identical transparency masks,
solid fills across both content areas and no bright gold edge.
