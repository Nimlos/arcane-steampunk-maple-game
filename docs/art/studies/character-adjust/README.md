# Character 03 · Attribute adjustment

![Attribute keys](adjust.png)

Draw one 17 × 17 cell at native resolution from the 102 × 17 strip.
All source rectangles start at y = 0. Keep the transparent corners and
leave focus gold to the surrounding row.

| State | Minus x | Plus x | Shape |
|---|---:|---:|---|
| Available | 0 | 17 | Raised face with a two-pixel foot |
| Pressed | 34 | 51 | Face and sign drop two pixels into the socket |
| Disabled | 68 | 85 | Broken rim and a single-pixel stroke |

The brass and plum come from the [equipment frame](../character-slot/).
All colours are local to this study.

Rebuild from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-adjust/adjust.lua
```
