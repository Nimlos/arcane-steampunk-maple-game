# Glasswater pipe bridge

Original single-asset study: `pipe-bridge.lua` and `pipe-bridge.png`.
Native canvas **384×32**, transparent outside the bridge and its integrated
end shoes. Local top-left anchor **(0,0)** places at world **(528,256)**,
screen **(528,194)** with camera (0,62). Parallax **100% (1.0)**.
One tag: **Static**, frame 1, **1000 ms**, held indefinitely. No host travel,
animated contacts, overlays or effects.

## Geometry checks

- Every pixel in x0–383, y0–15 is opaque: 6,144 pixels across the full span.
- All 5,120 pixels in x32–351, y16–31 are transparent: the **320 px pit**
  remains open. The two cast supports lie entirely within x0–31 and x352–383.
- At camera X304 the span is screen x224–607, y194–209; the supports end at
  y225. The patrol box x396–435, y162–193 is entirely above the art.
- Collars occupy local y2–15; none crosses the walking edge at y0.
- The requested edge-to-edge coverage intentionally uses the canvas edges
  instead of the usual one-pixel transparent margin. The lower silhouette uses
  the locked outline colour; the walking lip stays crisp and bright.

## Visual review

Inspected the actual PNG at native 1× against `glasswater-yard-v1.png`, whose
visible pipe at the right edge supplies three cues: a bright brass upper lip,
a dark cylindrical underside, and narrow encircling collars. All three survive:
local y0–3 holds the light, y6–15 turns into warm deep shadow, and seven narrow
collars interrupt the shaft below the walking edge. Shared `arcane.materials`
rivets detail the end saddles. Top-left lighting is consistent on both supports.

The target's tiny metallic scratches and rich colour variation are simplified
to broad locked-palette bands and short upper reflections. Compared at 1× with
the golden coat and sword PNGs, the dark outline and discrete brass highlights
remain compatible; the bridge uses much quieter detail over its long span.
No mana glow was added to this metal-only mechanism. Enlarged inspection of
frame 1 confirms continuous collar joins and attached support feet. No visible
defect required a local revision after the initial render. This is round 1;
there is no previous bridge study to compare. No target pixels were embedded,
traced or resampled, and no scene was assembled.

## Verification

Used the supplied art runner and workspace root:

- `study docs/art/studies/glasswater-pipe-bridge/pipe-bridge.lua`: initial
  render, then **two rerenders**, each byte-identical to the initial PNG.
- SHA-256: `68bd4da948f56ca485531188f8e2158081d2d6e0140ff960b49b933516ecc56e`.
- Pillow assertions passed for native dimensions, full opaque upper span,
  and fully transparent central lower rectangle.
- `lint` without arguments: **passed (4 assets, 28 studies)**.

The output is static; the offline gallery can hold the `Static` tag for review.
