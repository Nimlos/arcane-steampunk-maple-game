# Glasswater station terrain · #158 cinematic pass

[Lua](station-terrain-tiles.lua) · [Terrain strip](station-terrain-tiles.png) ·
[Yard 01](../../targets/glasswater-yard-v1.png)

Draw one 1280×368 frame at (−camera X, −62) with 100% horizontal
parallax. BankIvy repeats 12 frames of 250 ms each. The 15360×368
strip contains the full surface in every frame. Only trailing ivy
moves, with one pixel of wind displacement either way at its tips.
The stone, roots, rim and contact shadows remain fixed.

| Feature | World X inclusive | World Y inclusive | Screen top |
|---|---|---|---|
| Walls | 0–15 and 1264–1279 | 0–367 | −62 |
| Ground | 0–559 and 880–1279 | 288–367 | 226 |
| Raised block | 352–399 | 256–287 | 194 |
| Spring ledge | 1024–1263 | 192–207 | 130 |

All frames preserve the alpha channel of 8dcb243. Compare with the
16 px terrain grid in data/maps/box-expedition.tmj, excluding the bridge
at x528–911, y256–287 supplied by #161. The pit at x560–879 stays
transparent, as does the space below the ledge through y287.

The study extends a local palette copy for golden light, moss, flowers,
bark and wet stone. Broken highlights pick out upper-left rock edges.
Secondary roots spread through the midtones above cooler water shadows.
The extra vegetation stays inside the existing terrain silhouette.

## Living Bank · Approved 17 December 2026

The owner selected the Living Bank from `0c03648` after comparing it with
the static bank in the #172 scene. The native strip matches that study
byte for byte. All 12 frames also preserve the terrain alpha mask from
`e933cd0`. Keep the separate swaying bank reeds (#157) above the rim.

For the #172 handoff, set the Map terrain layer's animation tag to
`BankIvy` at speed 100 and offset 0. Existing layouts that request
`Static` show the first pose. Recheck the animated version at camera
X 0, 304 and 640, including the pit and bridge edges. Keep the final
scene review (#163) and gameplay integration (#146) separate.
