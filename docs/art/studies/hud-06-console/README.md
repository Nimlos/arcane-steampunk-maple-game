# HUD 06 · Winged console

![Transparent console](console.png)

A static 640×360 study of the [combat HUD](../../../ui/previews/hud-06.html).
The glass and chased brass build on the [health](../character-hp/) and
[mana](../character-mp/) studies. The sapphire ramp is local to this trial.
The painted liquid levels and 67% XP fill illustrate one moment.

Composite once with source-over after the world. Draw the map, icons,
numbers and button prompts above the console. Coordinates are native
pixels, with inclusive bounds.

| Element | Placement |
| --- | --- |
| Glass | Radius 29 at (48,311) and (592,311), surfaces at y 297 and 305 |
| Map content | x 12–122, y 11–50 |
| Round sockets | (320,306), (304,319), (334,319), icon radius 9 |
| Square sockets | x 236, 261, 379 and 404 at y 320, icons 17×17 |
| XP | x 180–461, y 351–355, labels at (154,353) and (486,353) |

Render from the worktree root.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
"$main/.venv/bin/python" tools/art/art.py study docs/art/studies/hud-06-console/console.lua
```
