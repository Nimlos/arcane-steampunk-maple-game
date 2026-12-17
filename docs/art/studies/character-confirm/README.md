# Character · Attribute confirmation

![Attribute confirmation plate](confirm.png)

Use this 332 × 218 plate for leaving with pending changes and cancelling
changes across several rows. Center it at origin (154, 71) on a dimmed
640 × 360 screen. The stepped corners are transparent. The frame uses the
[hand equipment panel](../character-hands/) palette and corner inlay.

Draw all text, buttons and focus separately. Coordinates are inclusive,
measured from the upper left of the plate.

| Overlay | Local x | Local y |
|---|---|---|
| Heading | 46–285 | 13–34 |
| Change count | 16–315 | 39–56 |
| Three 298 × 32 buttons | 17–314 | 65–96, 103–134, 141–172 |
| Footer | 42–289 | 184–205 |

Rebuild from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-confirm/confirm.lua
```
