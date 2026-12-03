# Art skill studies

The lower-city docks show the three art skills working at the same game scale. The dock
structures and platforms sit over a separate background. The mechanic and warrior
are drawn on a smaller pixel grid and appear at 2× in the scene.

| Study | Preview | Editable source |
| --- | --- | --- |
| Lower-city dusk background | [Background](lower-city-docks/background/preview.png) | [Lua](lower-city-docks/background/sprite.lua) |
| Dock decks and service house | [Foreground with warrior](lower-city-docks/foreground/preview.png) | [Lua](lower-city-docks/foreground/sprite.lua) |
| Lift mechanic | [Mechanic and warrior in the docks](lower-city-docks/lift-mechanic/dock-preview.png) | [Lua](lower-city-docks/lift-mechanic/sprite.lua) |
| One-sword warrior | [Transparent sprite at game scale](warrior/sprite-at-game-scale.png) | [Lua](warrior/sprite.lua) |

## Reproduce the renders

Run from the repository root with the usual art dependencies. The background and
foreground renderers export transparent layers next to each source. The character
runner generates a transparent render and a comparison sheet.

```sh
study=spikes/art-skill-studies
dock="$study/lower-city-docks"
.venv/bin/python .claude/skills/background-generator/scripts/render.py "$dock/background/sprite.lua"
.venv/bin/python .claude/skills/foreground-generator/scripts/render.py "$dock/foreground/sprite.lua" \
  --background "$dock/background/preview.png" \
  --player "$study/warrior/sprite-at-game-scale.png" --feet 271 291
.venv/bin/python tools/art/art.py render "$study/warrior"
.venv/bin/python tools/art/art.py render "$dock/lift-mechanic"
```

The character PNGs named `sprite-at-game-scale.png` are transparent 2× nearest-neighbor
copies of their single-frame renders. The mechanic in the combined preview stands
at x=197 on the same deck as the warrior. The platform gap and step height are
provisional pending a movement playtest.
