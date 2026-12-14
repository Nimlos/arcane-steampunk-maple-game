# The Aether Train · carriage study 01

[Native PNG](carriage.png) · [Lua source](carriage.lua) · [Sunset reference](../../targets/meridian-sunset-v2.png)

The approved 192×160 frame contains one static side view. The body continues past the
left edge. The visible bounds are x0–173 and y11–147 inclusive. Align the
rail surface at y148 and the boarding threshold at y124. A 48 px traveller
standing on that threshold would occupy y76–123. The dark opening spans
roughly x117–138, with a bright folded door to the right. Check clearance
for wide accessories before using this as an entrance. This is a material
study only.

## Rendering

From the checkout root, with the usual art environment set up, run

```sh
.venv/bin/python tools/art/art.py study docs/art/studies/aether-train/carriage.lua
.venv/bin/python tools/art/art.py lint
make -s gallery > /tmp/arcane-train-gallery.html
```

Select Carriage at 1×. The gallery holds the single frame for 1000 ms.
The direct artist session ended before reporting. A fresh render from the
recovered source matched the saved PNG byte for byte.

## Materials at gameplay scale

- The roof uses curved plum bands with small grouped breaks in the highlight.
  Compare the weathering on the curved top with the quieter wine panels below.
- The brass moulding puts a narrow bright lip above a dark bevel. Reuse this
  pattern on steps, then break the highlights around joints and fasteners.
- The dark recess in the doorway separates the amber glass from its surround.
  Look for the tread edges and the gap inside the handrail.
- The violet line runs from the floating crystal down through the pedestal
  and back under the skirt. The same sampled path drives the pipe and the
  light on a separate cel.

The Lua uses arcane.curves for ribs, arches and the conduit, arcane.lighting
for the crystal and pipe, and arcane.materials for brass and enamel. Extra colours are local to the
study. The shared palette and production assets are unchanged.

Compared with the carriage in #67, this version gives the opening more
depth and the roof a clearer roll. The approved concept has stronger
light reflected from the crystal onto the surrounding metal, more elaborate
botanical trim and more visible suspension. Check those details against
the readability of the door before adding more ornament.
