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
prints the self-contained HTML. Publish the HTML and PNG to the
[private review desk](../../production/art-previews.md) from the worktree.
Use the printed revision link for the Mac review.

## Version 1

Save each layout at `docs/art/scenes/<name>/scene.json`. Set `version` to 1,
give it a `title`, integer `width` and `height` in pixels (1–4096) and an
ordered array of 1–128 `layers`, back to front. The optional `target` is an
ID in [the approved registry](../targets/approved.json). The packer checks
its SHA-256 before embedding the reference. References never enter the frame.

Optional `cameraStops` lists up to eight increasing integer X offsets from
0 to 65536, starting at zero. The preview slider expands to the final stop.
The [factory](../../../factory/README.md#running-a-compositor-card) captures
each stop, animation transitions through the longest cycle and a round trip
at 60 Hz. Camera stops must include the full intended pan range.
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
| motion | Optional loop of timed position and opacity keys, independent of strip playback. |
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

## Layer motion

Use `motion` on a still image or animated strip. For example, these
keys shift a raft six pixels to either side over eight seconds.

```json
{"periodMs":8000,"offsetMs":0,"keys":[[0,0,0,100],[2000,6,-1,100],[4000,0,0,100],[6000,-6,1,100]]}
```

Each key gives time in milliseconds, horizontal and vertical offsets in
scene pixels and a percentage of the layer opacity. Use 2–64 strictly
increasing keys starting at zero and ending before the period. The last
key returns to the first at the loop boundary. The period is 1–3,600,000
ms. The optional time offset is 0–3,600,000 ms. Position offsets are
−4096 to 4096 and opacity is 0 to 100. All entries are integers.

The viewer and native renderer interpolate each channel linearly and round
to the nearest integer, with ties towards positive infinity. Apply the
offsets after camera movement and crossings. Match keys across attached
parts. For a shadow on the ground, copy only the horizontal motion.
Keep walkable platforms fixed. The walk preview’s **Replay motion**
button resets scene time and returns to the featured camera stop.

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

## Engine study: Meridian Gateway in Ebitengine

`cmd/game` renders the same `scene.json` in an isolated view.
Run `make pump` and press **4** to open it. Press **1**, **2** or **3**
to return to the rooms. Nothing in the study
reads or changes the world, and it changes no scene, art or collision. The
layout logic is `internal/scenestudy`, which never imports Ebitengine. The
PNGs and the scene are embedded by `docs/art/embed.go`.

| Key | Action |
|---|---|
| Left / Right, d-pad, stick | Pan the camera 2 px per tick, clamped to ±64 |
| V | Cycle the view: whole scene 1×, crop 2×, reference, split |
| T | Show frame time and allocations |

### Mapping 336×189 onto 640×360

The scene is 336×189 and 640/336 is 1.905, so no whole-number scale fills the
picture: 2× would need 672×378. The study never stretches. It offers two
mappings, both drawn with nearest-neighbour sampling:

| View | Scale | Scene pixels shown | Placement in 640×360 |
|---|---|---|---|
| Whole (default) | 1× | all 336×189 | x152–487, y85–273, centred on a border |
| Crop | 2× | x8–327, y4–183 (320×180) | fills the picture; 16 columns and 9 rows are off screen |

Scene pixel (x, y) lands at `dst + (x − src) × scale`. A larger display gets
the largest whole scale that fits in Whole (672×378 gives 2× with no crop).
The Reference view resamples the approved
[meridian-sunset-v2](../targets/meridian-sunset-v2.png) (1671×941) to 336×189
by box averaging and places it exactly as Whole does, so flipping V compares
frames pixel for pixel. Split shows the reference left of the gold divider
and the live scene right of it.

### What the study checks

Scene time is `floor(tick × 1000 / 60)` ms, so every frame is repeatable.
Parallax is `round(camera × percent / 100)`, halves rounding up, as the
offline renderer does. Tests in `internal/scenestudy` cover:

- pan in both directions and the ±64 clamp;
- the shift of each layer at both limits (skyline 16 px, koi 22 px, station 64 px);
- anchors: platform floor, trunk ground and carriage rail at y148, and the
  station layers keeping their spacing at any camera;
- occlusion: draw order, and the koi never showing through an opaque canopy pixel;
- loops: the koi repeats every 216 ticks (3.6 s), its crossing after 2880
  ticks (48 s), swim and crossing together after 8640 ticks; the trunk
  repeats after 768 ticks (five 2.56 s loops); the koi wraps only once it is
  fully off screen.

### Performance

Placing the layers for a tick, with the camera step, takes about 40 ns and
makes no allocations (`go test -bench . -benchmem ./internal/scenestudy`;
`TestPlaceAndStepDoNotAllocate` enforces zero). The CPU reference
compositor used by tests takes about 2.4 ms and 19 allocations; the game
draws with the GPU instead. Press **T** in the study for frame time and
allocations of the real draw (composition and presentation, without the
text overlay) averaged over the last 120 frames. The factory sandbox has no
GPU, so the on-device figures are the values the `study-stats` snapshot
shows; this README does not quote any.

### Findings

- The temporary sunset guide, canopy and platform each span exactly one
  screen, so panning exposes their edges. A real scroll needs wider art.
- Only the skyline has margin for parallax (16 px each side covers its 25%
  share of ±64). The koi is an animated crossing, so its 35% shift only moves
  its entry point. The values stay exploratory.
- The 65% koi is resampled once at load, so its drawing costs the same as a
  full-size sprite.
