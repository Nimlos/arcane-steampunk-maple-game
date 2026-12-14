# Shared Pixelaite drawing tools

The art runner and offline artist workspace load these Lua 5.4 modules
through the existing assets search path. The functions draw into ordinary
Pixelaite cels. They have no clock, random state or external dependencies.

## Curved conduit with two light bands

This small example uses colours from the master palette. For translucent
falloff, use colours with alpha in a study where the brief permits them.
The koi study used an outer alpha of 32/255 and an inner alpha of 84/255.
A single cel overwrites pixels. Put the solid frame in a separate cel above
the light so it stays opaque.

```lua
local curves = require("arcane.curves")
local lighting = require("arcane.lighting")
local s = px.sprite{w=64, h=32, palette=require("palette")}
local path = curves.cubic({5,18}, {18,5}, {32,27}, {58,12})
lighting.glow(s:cel("light", 1), path, {{3,"rune_d"}, {1.6,"rune"}})
s:cel("conduit", 1):path(path, "rune_l", false)
return s
```

- `curves.cubic(start, control1, control2, finish, steps)` returns both
  endpoints and rounded samples. The default 48 steps yield 49 points.
  Increase sampling on long paths if glow stamps leave gaps.
- `curves.contour(segments, steps)` joins a list of four-point cubic
  segments. Pass the result to `cel:poly(points, colour)` for a filled fin
  or `cel:path(points, colour, true)` for an outline.
- `lighting.glow(cel, points, bands)` stamps each band along the path from
  largest radius to smallest. Use one point for a lamp. This paints the
  chosen palette colours, with ordinary layer compositing. Light reflected
  off metal still needs deliberate placement by the artist.

Keep the palette, anchors and study-specific material choices in their
existing files. Introduce new shared helpers through a code change with
tests in `tools/art/tests/`. Render with two seeds and compare to the
reference PNG before adopting a helper in an existing sprite.
