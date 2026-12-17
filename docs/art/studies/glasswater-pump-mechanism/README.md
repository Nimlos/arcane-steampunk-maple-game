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

The pump starts at x35 and the wheel starts at x38. The upper collar of the
left post starts at x37, flush against the glass riser's fitting at x36.
Checked the alpha channels of #159 and #160 across all 40 frames. No opaque
pixels overlap and the glass windows stay clear.

## Visual comparison and revision

Compared the pump with the glass riser at native size against
`glasswater-yard-v1.png`. On the earlier wheel the lower-right rim became a
flat brown band and the long gold posts competed with the moving brass.
The revised wheel has a recessed channel between two polished lips. The six
rivets follow the spokes while the reflections stay fixed in the morning
light. A stepped brass hub surrounds a teal bearing.

The fluted iron columns carry brass collars and a carved header. Curved
brackets support its corners and form an arch below the wheel. The opening
keeps the landscape visible under the brace. The support legs remain longer
than the visible legs in the reference to reach the specified ground row.

## Validation

Use the repository art runner for `<art>` from the worktree root.

```sh
<art> study docs/art/studies/glasswater-pump-mechanism/pump-mechanism.lua
<art> motion docs/art/studies/glasswater-pump-mechanism/pump-mechanism.lua Pump --floor 160 --travel 0 --scale 1 --out /tmp/pump-review.png
<art> lint
```

Two renders matched byte for byte. The strip SHA-256 is
`39e71582a838b81bcd5ccc693a2c525002b766a9b4ff0078b836701670927bd0`.
