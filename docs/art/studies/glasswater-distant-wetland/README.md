# Glasswater distant wetland

[distant-wetland.lua](distant-wetland.lua) renders
[distant-wetland.png](distant-wetland.png), an original transparent **800×360**
orthographic landscape layer. Anchor and placement: **(0,0)** at camera X0.
Horizontal parallax: **25%**. The host samples source x0, x76 and x160 for
camera X0, X304 and X640 respectively. The specified screen waterline is y100;
do not add the camera Y62 to these authored screen coordinates.

Static tag **DistantWetland**, frame 1, **1600 ms**, held indefinitely. No host
travel, contacts, animation or effects. One cel contains all overlapping ranges.

## Native-size critique

Inspected the supplied `glasswater-yard-v1.png`, the rendered 800×360 PNG and
each 640×360 crop at 1×. Three reference cues survive:

- Blue hills overlap in three ranges at y56–89. Broad shoulders and unequal
  valleys preserve the target's open horizon without introducing buildings.
- The far range is pale and low contrast; nearer ridges deepen toward blue teal.
  Small left-facing light masses at (312,61), (365,73) and (530,84) describe
  illumination without outlining every crest.
- Low bank tongues and grouped sedges occupy y89–99. At (337,94) and (555,92),
  their irregular tops and subdued interior accents read as distant marsh,
  without the bright cap and dark face of a landing platform.

The target's intricate foliage and many tiny ridge highlights are simplified
to broad clusters and nine study-local atmospheric colors. The result is softer
and less saturated than the original. No concept pixels were embedded, traced
or resampled. The master palette and shared library files are unchanged.

Compared with `meridian-skyline/skyline.png`, this borrows soft overlapping
depth and quiet lower masses, replacing architectural silhouettes and warm
mauves with organic blue ridges. There was no prior wetland study to revise.
The golden body and drifting-stone-valley PNGs informed compact pixel clusters
and broad distant shapes; foreground outlines would be too strong here.

All three crops retain uninterrupted hills and banks to both edges. Crop x160
ends exactly at source x799. No bright landing-like edges were found. The first
render required no local revision after this inspection.

## Verification

Using the launcher-supplied art command:

```text
<art> study docs/art/studies/glasswater-distant-wetland/distant-wetland.lua
<art> lint
```

Rendered once and rerendered twice. Both rerenders matched the first PNG byte
for byte using `cmp` (exit 0). SHA-256:
`c66cfb1a32d820778162c679664c746e8a36c3a8d283404619c6a3c79af9fe26`.

Pixel checks: exactly 800×360; nontransparent bounding box is x0–799/y56–99;
all 800 pixels of row 99 are opaque. Rows **100–359 are fully transparent**,
including the HUD reserve. The transparent sky remains unpainted.

Global art lint passed: **4 assets, 25 studies**.
