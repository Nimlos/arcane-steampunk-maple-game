# Character · Effect duration

![Timed, expiring and permanent effects](duration.png)

The transparent 54 × 18 strip uses the [combat insignia](../character-icons/)
colours. Draw one 18 × 18 cell at native size beside the live countdown
or the word “Permanent”. All cells start at y = 0.

| Source x | Frame | Use |
|---|---|---|
| 0 | timed | More than 10 seconds remain |
| 18 | expiring | Up to 10 seconds remain while active. The watch gains an exclamation mark. |
| 36 | permanent | No expiry |

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-duration/duration.lua
```
