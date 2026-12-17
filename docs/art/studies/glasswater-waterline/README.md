# Glasswater waterline

[Lua source](waterline.lua) · [Animation strip](waterline.png) · [Yard reference](../../targets/glasswater-yard-v1.png)

Place this transparent scenery layer above Living Bank at world (0, 274)
with 100% parallax. Each 1280×64 frame covers both banks and leaves
x560–879 clear under the bridge. The stone and water meet above the HUD
at y306. The lowest reflections continue behind it.

The Waterline tag loops through 16 frames at 125 ms each. Reflections
move up to two pixels either way around the fixed stones. The local
palette picks up the slate of the bank and the blue of the water surface.

Regenerate from the project root with the art runner.

```sh
.venv/bin/python tools/art/art.py study docs/art/studies/glasswater-waterline/waterline.lua
```
