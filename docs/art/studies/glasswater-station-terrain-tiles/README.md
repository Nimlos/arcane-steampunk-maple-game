# Glasswater station terrain

One original Lua terrain surface, built from reusable stone, root, rim and patch functions. No atlas cropping, scene assembly, pipe or supports. Round 3 continues the existing deliverables and addresses the three material findings; the footprint is unchanged.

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

Preserved cues: a crisp golden walkable rim, cool shaded stone beneath it, and thin branching roots descending into the face. The block keeps the same material treatment as the ground. The ledge remains a shallow 16 px strip with unobstructed space below. Top-left facets and dark right/bottom joints give the stone directional shading consistent with the golden set.

Round 3 revisions: replaced aligned courses with unequal polygonal rocks and nonaligned fractures, with upper-left facets and irregular dark pockets. Replaced the continuous gold rail with short clusters whose downward edges vary from roughly 3–27 px. Varied root spacing and lengths and added secondary forks and finer branches. The root near world x43/y291–330 has a lit curved trunk, a left fork and additional branching into nearby fractures. These changes directly address all three review findings.

Final 1× camera checks at X=0, 304 and 640 show legible platform ends at world x559 and x1024 and no roots escaping into the pit or ledge clearance. At camera X=304 the west ground ends at screen x255; at camera X=640 the ledge starts at screen x384, with its underside clear. Unlike the preceding study, the joints no longer form continuous horizontal masonry rows and the rim no longer has a straight gold underside.

Simplifications: the locked palette has no foliage green, so moss uses gold-brown tones. Stone facets are larger and simpler and roots sparser than the target's lush detail. Water, flowers, tall grasses, machinery and background scenery are outside this terrain deliverable. The exact collision footprint takes precedence over grass projecting above walkable tops. Boundary walls intentionally meet canvas edges.

## Verification

Using the supplied art runner with this workspace root:

1. `study docs/art/studies/glasswater-station-terrain-tiles/station-terrain-tiles.lua`
2. Visually inspect the native PNG and camera crops; revise and render.
3. Rerender the final Lua twice; compare PNG bytes with the preceding render. All three SHA-256 values match: `51c5f60c5e38114beafadce4e7d00f658574f9050a52f12f792f5ee7dd604654`.
4. Exhaustive alpha bounds check: PASS.
5. `lint` (without arguments): PASS, 4 assets and 26 studies.

Only the Lua, rendered PNG and this README are deliverables. Inspection crops are disposable.
