# Shared Pixelaite drawing tools

The art runner and offline artist workspace load these Lua 5.4 modules
through the existing assets search path. The functions draw into ordinary
Pixelaite cels. They have no clock, random state or external dependencies.

See [animation review and joint helpers](animation.md) for tagged motion, foot contact,
cloth lag and effect registration.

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

## Brass and weathered enamel

The [train carriage](../../docs/art/studies/aether-train/carriage.lua) uses
`arcane.materials` for repeating details. Pass colour names from the sprite's
palette. Keep artwork-specific geometry, wear placement and highlights in
the drawing. The brass ramp has six entries from deepest shadow to glint.

```lua
local materials = require("arcane.materials")
local brass = {"gold0","gold1","gold2","gold3","gold4","gold5"}
-- With the carriage palette and a cel named c:
materials.molding(c, 0, 46, 173, brass)
materials.rivet(c, 18, 103, brass, true)
materials.scuff(c, 5, 21, 6, "plum4", "plum3")
materials.enamel_patch(c, 3, 25, 4, "plum3", "plum1")
```

Moulding is six pixels high. Its reflections stay inside the supplied width.
A rivet is 2×2 with either a bright or muted top-left corner. Scuffs use a
thin reflection and shorter echo. Enamel chips need at least three pixels
of width. Cluster them on the lit roll of a surface and leave the underside
quiet so the object still looks curved at 1×.

## Motion

`require("arcane.motion")` uses turns, with one turn per cycle. Draw the
first pose, then call `motion.loop(sprite, tag, frameCount, frameMs, draw)`.
The callback receives the frame number and phase for frames 2 through N.
Each starts as a fresh copy of the first frame. Shift moving cels with
integer offsets and keep floor contacts separate. The first pose is not
repeated at the end. See the [hovering trunk](../../docs/art/studies/aether-luggage/trunk.lua).

- `phase(frame, count, offset)` converts a one-based frame to a wrapping fraction.
- `ease(t)` smooths a clamped 0–1 ramp. `pulse(t)` rises and falls once per turn.
- `bob(t, amplitude)` gives a smooth, integer-rounded oscillation about zero.
- `particle(t, x, y, dx, dy, sway)` returns rounded position and a fade envelope
  for a single lifetime. Use a fixed phase offset per particle and map the
  envelope to palette bands. A zero envelope should draw nothing.
