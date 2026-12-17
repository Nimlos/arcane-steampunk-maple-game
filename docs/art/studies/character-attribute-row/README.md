# Attribute preview row

![Ordinary, focused, edited and edited focused rows](row.png)

Crop a 264 × 24 cell at y = 0 from the 1056 × 24 strip. The starting x
coordinates are 0 for ordinary, 264 for focused, 528 for edited and 792
for edited with focus. Draw at native size with alpha blending.

Focus adds one gold outline and a plum fill. An uncommitted edit adds a
mint inlay at x 2–3, y 6–17. Draw the contents separately using inclusive
coordinates from the top left of each cell.

| Content | x | y |
|---|---|---|
| 20 × 20 insignia | 6–25 | 2–21 |
| Attribute name | 34–129 | 2–21 |
| Controls and old → new values | 134–258 | 3–20 |

Rebuild from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-attribute-row/row.lua
```
