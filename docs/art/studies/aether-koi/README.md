# Aether koi — issue 68

Approved study, pass 2 · [koi.lua](koi.lua) and
[koi.png](koi.png). Native canvas **160×80**, occupied bounds x10–154,
y7–69 (**145×63**). Transparent background, one frame, no environment.

## Reproduce and inspect

From the main checkout with the art environment installed, run

```text
.venv/bin/python tools/art/art.py study docs/art/studies/aether-koi/koi.lua
.venv/bin/python tools/art/art.py lint
```

## Pass 2 — light and glass

This revision reconstructs the interrupted artist run from logged edits.
The final lower-fin falloff adjustment was recreated. The PNG checksum
differs from the interrupted run. The bounds, alpha histogram totals and
sampled face and glass opacities match its report. Seeds 1 and 9187 render
identical pixels. The approved version uses the shared arcane.curves and arcane.lighting modules.

The study extends a local copy of the palette with RGBA entries. The
shared palette and art lock stay unchanged. A rear light layer follows
the lift conduit, the hull carries the cabin and the near fin overlays it.
The new PNG has 2,095 partially transparent pixels across 53 intermediate
alpha values, 2,508 opaque pixels and 8,197 clear pixels. The dorsal membrane
at (65,13) has alpha 56, the head glazing at (137,39) has alpha 128 and
all four sampled passenger faces remain opaque.

On sunset pink the glass lets the sky through and reflected light ties
the lower brass fittings to the violet conduit. The first version has
stronger contrast along the tail and fin tips. Check both versions at
1× against light and dark scenery before settling the edge treatment.
The cabin is still relatively solid so all four occupants remain legible.

## First pass observations

Inspected the actual PNG at 1× and 5× nearest-neighbour enlargement. Compared
at native scale with the ferry in `baseline-67.png` (x270–399, y85–134), and
with an inspection-only reduced crop of `meridian-sunset-v2.png`. Read the full
attached target and both approved concept PNGs before drawing. Inspection
images are disposable and are not deliverables.

### Visual review of pass 1

| Target cue | Native-scale result and simplification |
| --- | --- |
| Graceful whole-koi anatomy | Narrow tail joint, forked swept tail, rounded shoulder, small mouth, barbel, tall recurved dorsal sail and long lower fins. The silhouette is more curved and extended than #67's angular, shallow ferry. Ray intersections remain coarser than the sunset target. |
| Luminous glass and curved brass ribs | Seven individually curved ribs wrap a continuous warm saloon. Pale slanted reflections cross violet upper glass; darker lower glass and warm brass undersides establish volume. Four tiny occupants, pendant lights and a rear parcel remain visible. Reflections and the cabin imply glass; it does not transmit the background. |
| Violet propulsion and delicate luminous fins | Exposed dark-purple caudal pipe, metal clamps, circular lift fitting, illuminated belly line and restrained tail wake connect the machinery. Fine rays and pale edges describe violet membranes. The locked palette produces lavender/ivory accents, with a small cyan-white wake, rather than the target's saturated violet bloom. |

Compared directly with `assets/concept/sky-fish-passage/render.png`, this keeps
the continuous curved glazing, visible travellers, whole-fish profile and exposed
lower pipe. It exchanges that reference's blue glass and broad cream fins for
the sunset target's violet glass and fine gold framing. The seating, parcels,
overhead lamps and liquid-mana fitting borrow functional cues from
`assets/concept/sky-fish-interior/render.png`; the interior's detailed reservoir
and plumbing are compressed to a few pixels.

Material review: brass uses narrow ivory/gold upper-left highlights, ochre faces
and brown undersides; glass uses larger violet facets and aligned reflections;
the cabin uses warm peach light over a dark floor. These share the golden body,
coat and hat's palette ramps and pixel outlines. The ferry deliberately carries
more detail than those character assets. Dark outside contours are selectively
overlaid by lit fin and brass edges.

Internal refinement after the first render: passenger heads at x71,84,97,111
were occluded by ribs. Moving the figures four pixels left into the clear bays
restored four readable silhouettes. Added lower glass reflections at x75–107,
y42–46 and head reflections at x130–146, y31–45. Re-rendered and inspected both
scales before linting. The final image has stronger light, material separation
and rounded framing than #67; its cabin still reads more like a cutaway than
clear curved glass. Fin membranes are opaque palette colours, not true partial
alpha. The target's fine filigree, soft glow and nuanced translucency remain
beyond this native-scale treatment. These are review limitations, not a claim
of visual approval.

## Techniques and gallery

Hand-authored cubic curves are sampled deterministically and rounded to the
native pixel grid. Filled curved contours establish the hull and fins; layered
facets, paired rib strokes, short reflection clusters and a reused passenger
function supply the detail. No concept pixels enter the Lua or delivered PNG.

The existing offline gallery discovers PNGs recursively in `docs/art/studies`.
Its actual `gallery.entry` loader successfully loaded this Lua/PNG pair:

| Group | Tag | Frames | Duration | Native size |
| --- | --- | --- | --- | --- |
| Studies | Koi | 1–1 | 1800 ms, static hold | 160×80 |
