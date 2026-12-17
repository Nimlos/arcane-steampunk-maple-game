# Settings 01 · Twilight reed valley

[Open the assembled Settings preview](../../../production/settings/review/settings-01-assembly.html)

![Native 246 × 122 landscape](plate.png)

[Editable Pixelaite source](plate.lua) · [Native Interface target](../../targets/settings-01-interface-v1.png) · [Art direction](../../../production/settings/art-direction.md)

Original artwork authored for this project in Lua using the [world palette](../../../../assets/palette.lua). The approved target guided composition only. All marks come from the source here, with no imported pixels or third-party artwork.

## Placement

Use the full opaque frame at (0, 0), width 246 and height 122. The top-left pivot (0, 0) lands at (371, 80) on the 640 × 360 screen. All four source insets are zero. The host clips the corners to a 5 px radius. Hold frame 1 of `Static` indefinitely (1000 ms nominal duration) with a fixed camera.

The three 48 px figures stand on the line at local (33, 106), (114, 106) and (195, 106). The shelf projects below the y 6–24 label band. The low-contrast strip leaves room for the warning ellipse centred at (131, 109) with radii (49, 9). The host supplies labels, figures, effects and warning separately.

## Review and regeneration

At native size the first shelf tapered to a single point at (110, 53). Split rock faces near x 90 and 124 now break that silhouette. Fir groves and short reflections separate the two banks around y 80. The locked palette gives the reeds an ochre and teal cast.

From a session worktree under `.worktrees/`, run

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/settings-01-plate/plate.lua
sha256sum docs/art/studies/settings-01-plate/plate.png
```

Two renders matched SHA-256 `0184a70c95b7a33497dbe404279ba281fa43ec650905438f6c291cc3ce21ac28`. The output uses 11 world colours and alpha 255 throughout. All three pivots fall on the continuous turf edge.
