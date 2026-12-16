# Glasswater glass riser

One transparent mechanism overlay, drawn from original Lua. Deliverables:
`glass-riser.lua` and `glass-riser.png`. No separate mechanism or scenery is included.

## Registration and playback

- Native frame: **144×160**. PNG: 40 frames left to right, **5760×160**.
- Top-left placement: **(128,66)** at camera X 0; **100% parallax**.
- Tube axis: **local x25 → screen x153**.
- Bottom registration anchor: **(25,160) → screen (153,226)**. This is the
  canvas baseline, not a new foot: the riser's lowest collar ends at local
  row 136, and transparent padding preserves the requested registration.
- Tag **`Rise`**: poses 1–40, **50 ms each**, **2000 ms loop**. Pose 1 is the
  reference pose, with three separate heavy violet drops.
- Host travel: **0**. All motion is internal: the liquid rises 1 px per pose,
  40 px per cycle. No ground contact or actor contact poses apply.
- Overlay timing: run `Rise` continuously over the separate mechanism #159;
  no impact effect or dependent clip. Glass and fittings stay fixed throughout.

## Visual review

Compared the rendered PNG with `glasswater-yard-v1.png` side by side at 1×.
The narrow open glass column retains transparent window centres; the four
gold collars remain centred on rows **14,53,93,133**. The three violet bulbs
retain long upper necks, broad lower bellies and a top-left liquid glint.
Their reference-pose bellies sit near local rows 33,73,113, matching the target.

The target's very fine gold engraving is simplified to continuous lit rims
and paired fasteners. Its saturated violet is reduced to the locked palette's
plum ramp; the fluid stays distinct from the cool glass. Golden hat/body PNGs
were checked at native scale for one-pixel outlines and brass shading depth.
There was no prior riser study in this workspace.

Inspected all `Rise` poses using the motion sheet at **1×** and collar crossings
at **4×**. In pose **13**, the leading neck is behind the upper fitting while
the heavy belly remains below it. In pose **19**, the outgoing belly is below
each collar while the following neck emerges above the next: fittings cover
the intervening liquid. Pose **23** continues that emergence without a jump.
Pose **40 → 1** advances the visible train upward by exactly one pixel, with
no duplicate end pose or flash. Drops enter and leave at terminal collars;
periodic copies prevent any reset inside a clear window.

The initial critique found no broken silhouette, stray pixel, shifting fitting
or exposed reset requiring a redraw. Transparent centres and fixed cyan
reflections keep the glass readable without painting over the host mechanism.

## Verification

Used the supplied art runner with this workspace root:

```text
<art> study docs/art/studies/glasswater-glass-riser/glass-riser.lua
<art> motion docs/art/studies/glasswater-glass-riser/glass-riser.lua Rise --scale 1 --out .tmp/rise-1x.png
<art> lint
```

Rendered once, then rerendered **twice** and compared the full PNG bytes: identical.
SHA-256: `bdae716431ac92e8bc3ec9b5d88a15cce01ad5088e31c57544a56a752cebdff0`.
Art lint passed: **4 assets, 27 studies**.
All four collar bands and the left glass reflection were also checked pixel
for pixel across all 40 poses: stationary. Native dimensions verified.
Offline factory playback remains the playback review; no browser was opened.
