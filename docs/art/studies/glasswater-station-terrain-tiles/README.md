# Glasswater station terrain

One original Lua terrain surface, built from reusable stone, root, rim and patch functions. No atlas cropping, scene assembly, pipe or supports. Round 5 retains the existing implementation and artwork, including the golden fringe, as explicitly approved in owner feedback. No artistic changes were made.

- Native PNG: **1280×368**, transparent outside terrain.
- Anchor: upper-left world **(0,0)**. Draw at **(0,−62)** for camera Y=62; subtract camera X from its horizontal position.
- Parallax: **100%** on both axes.
- Static tag: `Static`, frame 1, **1000 ms**; no motion or effects.
- Source: `station-terrain-tiles.lua`; output: `station-terrain-tiles.png`.

## Bounds evidence

All ranges are inclusive. An exhaustive alpha-mask comparison checked all 471,040 pixels against the union of these rectangles, with zero mismatches.

| Part | World X | World Y | Screen top at camera Y=62 |
|---|---|---|---|
| West wall | 0–15 | 0–367 | −62 |
| East wall | 1264–1279 | 0–367 | −62 |
| West ground | 0–559 | 288–367 | 226 |
| East ground | 880–1279 | 288–367 | 226 |
| Block | 352–399 | 256–287 | 194 |
| Spring ledge | 1024–1263 | 192–207 | 130 |

Pit x560–879 is fully transparent. Under the spring ledge, x1024–1263/y208–287 is fully transparent. The walls remain exactly 16 px wide. Terrain ends at screen y305, leaving the bottom 54 px HUD strip clear.

## Visual review

Compared the attached `glasswater-yard-v1.png`, the rendered surface, and native 640×360 inspection crops at camera X=0, 304 and 640. Golden body and hat PNGs supplied outline and palette comparisons only.

Preserved cues: a golden walkable rim, cool shaded stone beneath it, and spreading roots descending into the face. The block keeps the same material treatment as the ground. The ledge remains a shallow 16 px strip with unobstructed space below. Top-left facets and dark right/bottom joints retain the prior stone treatment.

Round 4 revisions: replaced the bright continuous fringe and narrow vertical moss drops with broad, irregular overlapping leaf lobes, dark gaps, sideways growth and shorter isolated highlights. The walkable edge stays at exactly y288. Replaced thin angular roots with cubic trunks that taper from several pixels into fine tips, dividing into uneven lateral and descending branches. Selected root systems around world x24–105 and x364–445 now spread across several stones. Checked the trunk near x405/y291 and its forks around y313–337 at 1×: the thick upper section splits sideways across the face before tapering downward.

At native 640×360, camera X=0, 304 and 640, the ground, block and ledge tops read at screen y226, 194 and 130. The west edge ends at screen x255 with camera X=304; the spring ledge begins at screen x384 with camera X=640. Roots stay inside stone; the pit and space under the ledge remain clear. Compared with round 3, broader foliage patches replace the repeated metal-drip impression and fewer, larger root systems replace sparse angular strands. The reference remains richer and greener; the candidate preserves its warm organic rim over cool rock using the locked palette.

Simplifications: the locked palette has no foliage green, so moss uses gold-brown tones. Stone facets are larger and simpler and root systems sparser than the target's lush detail. Water, flowers, tall grasses, machinery and background scenery are outside this terrain deliverable. The exact collision footprint takes precedence over grass projecting above walkable tops. Boundary walls intentionally meet canvas edges.

## Verification

Round 5 rechecked the approved PNG against `glasswater-yard-v1.png` and the golden body and hat at 1×. Native camera crops at X=0, 304 and 640 confirm the golden rim, cool faceted stone and branching roots remain unchanged from round 4. The root near world x405/y291 still divides across the face; the block and shallow spring ledge retain crisp tops. The target's foliage remains simplified to the approved gold-brown patches. Both fresh rerenders are byte-identical to the supplied PNG; all 471,040 alpha-mask pixels match the bounds table above.

Using the supplied art runner with this workspace root:

1. `study docs/art/studies/glasswater-station-terrain-tiles/station-terrain-tiles.lua`
2. Visually inspect the native PNG and camera crops; revise and render.
3. Rerender the final Lua twice; compare PNG bytes with the preceding render. All three SHA-256 values match: `dd841024a084c1c947e35e480ae0923b2a91f5943e5461fdf799adbb964c12a2`.
4. Exhaustive alpha bounds check: PASS.
5. `lint` (without arguments): PASS, 4 assets and 26 studies.

Only the Lua, rendered PNG and this README are deliverables. Inspection crops are disposable.
