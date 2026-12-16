# Glasswater pump mechanism

One original Lua mechanism study, with its inseparable flywheel, crank, rod,
piston and fixed frame. No riser, scenery or game changes.

- Source: `pump-mechanism.lua`; rendered strip: `pump-mechanism.png`.
- Native frame: **144×160**, transparent. Strip: 5760×160, 40 frames.
- Top-left placement/anchor: **(128,66)** at camera X 0; parallax **100%**.
  Local wheel centre **(81,54)**, outer radius **43**. Supports occupy row
  **159** (world row 225); floor is row 160. Host travel: **0**.
- Gallery tag: **Pump**, poses 1–40, **50 ms each**, **2000 ms** per revolution,
  clockwise. No duplicate terminal frame, overlays, particles or separate clocks.

## Geometry and motion evidence

For phase a, crank joint K=(81+29 cos(a),54+29 sin(a)). Piston joint
P=(60, Ky+sqrt(59²−(Kx−60)²)). Thus the analytic crank radius is 29 and rod
length is 59 throughout. Joint coordinates are rounded only for drawing.
Measured rounded rod lengths over all 40 poses: **58.138–59.933 px**,
within 0.94 px of nominal. Piston travels once down and once up per turn;
its rounded extremes are y139 at poses 12–13 and y75 at pose 36.

Checked all poses on the native motion sheet, with enlarged crossing review.
Pose 12: lower pin remains fully visible above the collar after moving that
collar to y146. Pose 36: upper crosshead remains within the guides after
extending them to y72. Poses 28 and 35: teal rod crosses in front of spokes
and axle with continuous edges and attached pins. Six spokes remain individually
readable except for intentional rod/structural occlusion. Fixed bearing brace,
rails and columns retain their positions. All 40 ground-row byte strings match.
Every pose has ground contact; no host displacement or foot animation applies.

Pose 40 → 1 advances the same 9 degrees as every other interval; crank joint
advances (110,49) → (110,54), piston y81 → y85, without a repeated pose or
light reset. Playback itself is reserved for the launcher's offline gallery.

The entire drawing starts at x35; the wheel starts at x38, leaving x0–34
transparent throughout. This gives 10 px from the specified riser centre x25
to the nearest support and 13 px to the rim. Against the reference's roughly
16 px tube envelope (x17–33), x34 remains clear. The separate #160 asset was
not supplied, so its eventual fittings must respect this reserved envelope.

## Visual comparison and revision

Compared the supplied `glasswater-yard-v1.png` and actual render at 1×.
The open circular brass silhouette survives at the requested wheel centre;
the teal diagonal linkage and bright brass pivot caps survive in the front
layer; slender upright columns, collars and a level header preserve the
reference's framed machine silhouette. Upper-left highlights and warmer
lower-right shadows use the locked palette. Compared the golden body and
sword PNGs for dark outline weight and brass/teal material separation.

Fine engraving and densely mottled photographic-scale glints are simplified
to broad metal faces, six clear spokes, header rivets and isolated highlights.
The specified 160 px canvas produces longer lower supports than the reference's
visible machine. Mana glass belongs to #160 and is intentionally absent.
No previous pump study was present. The first render's short guides and
overlapping bottom collar were locally corrected; final extreme-pose inspection
confirmed both fixes. The reference was viewed only, never traced or sampled
into this original Lua drawing.

## Validation

Commands use `<art>` for the exact factory runner supplied with this card:

```text
<art> study docs/art/studies/glasswater-pump-mechanism/pump-mechanism.lua
<art> motion docs/art/studies/glasswater-pump-mechanism/pump-mechanism.lua Pump --floor 160 --travel 0 --out .tmp/pump-motion.png
<art> motion docs/art/studies/glasswater-pump-mechanism/pump-mechanism.lua Pump --out .tmp/pump-final-motion.png
<art> motion docs/art/studies/glasswater-pump-mechanism/pump-mechanism.lua Pump --scale 4 --out .tmp/pump-final-4x.png
<art> lint
```

Final source rendered twice; `cmp` returned 0 for the two PNGs.
SHA-256: `7fa04a500fde57be5f32c24938e64cdb07d3575d97444286c988298a56f29390`.
Global lint passed: **4 assets, 27 studies**. Motion sheets and inspection
crops are scratch only; the Lua, native strip and this README are deliverables.
