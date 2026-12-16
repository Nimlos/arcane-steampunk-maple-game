# Scene layouts

A layout places static PNG layers and animated Pixelaite strips in an offline study. The same renderer
powers the gallery preview and headless PNG export. It does not import art
into the game or change collision. Start from [Meridian Gateway](meridian-gateway/scene.json).

From a worktree root, run

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
"$main/.venv/bin/python" tools/art/scene.py docs/art/scenes/meridian-gateway/scene.json --html /tmp/scene.html --png /tmp/scene.png
```

Omit `--png` to skip Playwright and Chromium. With no flags the command
prints the self-contained HTML. The Mac shortcut `arcane_art` lists layouts
under **Scenes** when the desktop checkout contains them. For an unmerged
worktree use `scp home:/tmp/scene.html ~/Downloads/ && open ~/Downloads/scene.html`.

## Version 1

Save each layout at `docs/art/scenes/<name>/scene.json`. Set `version` to 1,
give it a `title`, integer `width` and `height` in pixels (1–4096) and an
ordered array of 1–128 `layers`, back to front. The optional `target` is an
ID in [the approved registry](../targets/approved.json). The packer checks
its SHA-256 before embedding the reference. References never enter the frame.

Optional `cameraStops` lists up to eight increasing integer X offsets from
0 to 65536, starting at zero. The preview slider expands to the final stop.
The factory captures each stop at 0 ms and also at 500 ms for animated scenes.
For the expedition use `"cameraStops": [0, 304, 640]` and apply the camera Y
offset when positioning layers. An omitted list gives one view at X 0.

| Layer field | Meaning |
|---|---|
| id | Unique label |
| image | Repository-relative PNG in docs/art/scenes, docs/art/studies, assets/sprites, assets/gear or assets/golden. Without animation a strip is treated as one image. |
| x, y | Integer top-left pixel coordinates including transparent padding, −65536 to 65536. The canvas clips out-of-bounds pixels. |
| scale | Optional integer percent from 1 to 400, default 100. Nearest-neighbour sampling with rounded dimensions. |
| opacity | Optional integer percent from 0 to 100, default 100. |
| parallax | Optional integer percent from 0 to 400, default 100. X shifts by the rounded product of camera X and this fraction. Zero stays fixed. |
| animation | Optional object selecting a Pixelaite timeline. See below. |
| shadows | Optional contact rectangles [local x, local y, width, height, "#rrggbbaa"] drawn just behind the image with its transform. |

**Save layout** downloads editable JSON. To adopt a change, inspect the
download, copy it over the intended scene definition and rerender. Visibility
toggles and the camera slider are inspection controls. **Save PNG** captures
the current view including those controls' effects. Headless export uses
camera zero and all layers visible. Use the same Chromium build for byte
comparisons. Different browser engines may round or encode pixels differently.

## Animation

Add `"animation": {"tag": "Trunk", "speed": 100, "offsetMs": 0}` to a
layer to play its horizontal strip. An empty object plays all frames.
The packer reads durations and inclusive tag bounds from the paired Lua
source, validates the strip dimensions and embeds the timing in the page.
Use trusted checkouts as for the gallery. No Lua runtime is needed to view
the finished page.

Speed is an integer percent from 1 to 400 (default 100). Offset is a
nonnegative integer up to 3,600,000 ms (default zero) in clip time.
Each layer samples `(sceneMs × speed / 100 + offsetMs) modulo clipDuration`.
Camera and visibility do not reset phase.

For a rightward crossing, set `travelMs` in the animation object. Zero
(the default) holds the X position. A positive integer up to 3,600,000
sets the time for a complete pass, including the scaled sprite width.
Horizontal movement uses scene time independently of clip speed and
offset. The sprite re-enters from the left after it fully exits right.
The editor's **Crossing ms** field saves this setting.

The scene opens paused at zero. Play runs all clips. Scrubbing pauses
playback. The slider follows successive windows as long as the slowest
loop. Start returns to zero without undoing edits. Choose an animated
layer to adjust its timing. Save PNG pauses on the visible frame.
For a repeatable sample add `--time-ms 640` to the PNG command above.
Without this option export samples time zero.

## Meridian Gateway

The 336 × 189 layout places the [skyline](../studies/meridian-skyline/README.md)
behind the koi. At 25% parallax its 16 px margins cover the full ±64 px
camera range. At camera zero the clock face is at (232, 49). Hide **City and
clock tower** to see the earlier station.

The [platform study](../studies/meridian-platform/README.md)
sits behind the canopy. Its local floor at y39 aligns with world y148 when placed
at (0, 109). Also hide **Platform and railings** at camera zero to compare with
the reviewed second assembly.
The carriage extends off the left edge, the trunk is grounded at local y56,
and the airborne koi recedes behind the pillar. Select Aether koi and set
scale and opacity to 100, X to 128 and Y to 40 for the earlier framing.
Reset restores the reviewed framing. The ferry travels right over 48 seconds
at 65% scale. Set Crossing ms to zero to inspect the swim cycle in place.

The sunset, hills and flat platform are a temporary fixed guide. Open
[backdrop.html](meridian-gateway/backdrop.html) and save its canvas to
regenerate `sunset.png`. The canopy, platform and guide each span one screen.
Panning exposes their edges. Production scrolling needs wider artwork and
map anchors. The parallax values are exploratory.
