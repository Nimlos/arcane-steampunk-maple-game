# Settings 01 · Floating reed beds

[Open the assembled Settings preview](../../../production/settings/review/settings-01-assembly.html)

![Native 246 × 122 landscape](plate.png)

[Editable Pixelaite source](plate.lua) · [Native Interface target](../../targets/settings-01-interface-v1.png) · [Art direction](../../../production/settings/art-direction.md)

Original artwork authored for this project in Lua using the [world palette](../../../../assets/palette.lua). The approved target guided composition only. All marks come from the source here, with no imported pixels or third-party artwork.

## Placement

Use the full opaque frame at (0, 0), width 246 and height 122. The top-left pivot (0, 0) lands at (371, 80) on the 640 × 360 screen. All four source insets are zero. The host clips the corners to a 5 px radius. Hold frame 1 of `Static` indefinitely (1000 ms nominal duration) with a fixed camera.

The three 48 px figures stand on the line at local (33, 106), (114, 106) and (195, 106). The shelf projects below the y 6–24 label band. The warning ellipse sits at (131, 109) with radii (49, 9). The host draws the violet veil over the daylight plate, then adds labels, figures, effects and warning separately.

## Reference and composition

Expand [Artist references and daylight artwork](../../../production/settings/review/settings-01-assembly.html#landscape) to compare the two crops with the new plate at native size.

The [original Interface study](../../../ui/previews/settings-01.html) takes its 246 × 122 landscape from (205, 151) in [the tracked HUD illustration](../../../ui/previews/images/hud-tracked.png). Review the raw crop for the water, hanging roots and foreground plants. Review the same crop under the study’s `#100b28a8` veil for contrast around the travellers. The scorpion and HUD belong only to the reference.

The world palette shifts the lake towards teal, with steel reflections and mint glints. Violet springs trail from two floating reed beds. A low bank of golden sedge and split rock frames the open water behind the three figures.

## Regeneration

From a session worktree under `.worktrees/`, run

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/settings-01-plate/plate.lua
sha256sum docs/art/studies/settings-01-plate/plate.png
```

Two renders matched SHA-256 `0edb58ef69ec0aaba17619c51e4feed965086b9ff15440e5f8dbe4485e844c10`. The output uses 19 world colours and alpha 255 throughout.
