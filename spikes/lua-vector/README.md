# Can the Lua art become vector art?

**Yes, with a selective redraw.** Scene placement, depth, timing, pose
anchors and much of the geometry carry over. The largest art cost is
turning pixel patterns into shapes that still look intentional at 2× and
3×. The largest runtime risk is the size of the animation assets.

This is an isolated rendering experiment against f0f7b08. It leaves the
art lock, game, source artwork and Pixelaite unchanged.

## Run from the worktree root

Use the main checkout's existing art environment and Chromium. Run only
with trusted local scripts. The experiment uses the art runtime directly.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
python="$main/.venv/bin/python"
out="$(mktemp -d)"
"$python" spikes/lua-vector/audit.py
"$python" spikes/lua-vector/build.py "$out"
"$python" spikes/lua-vector/check.py "$out"
echo "$out/index.html"
```

Open the printed file in a browser. Use Split view to drag across the
Traveller. Switch between Direct export and Redrawn to isolate the
manual work. Select 1× to judge readability, then 2× or 3× to inspect
the shape edges. The page embeds rendered PNGs for playback. The SVG
buttons save the redrawn stills. Both SVG versions are also in the output
folder. The checker verifies path-only SVG content, downloads, the idle
loop and sole baseline across all three versions, room and size controls, and a narrow phone layout.

## What was tested

One existing camera stop each in [Bellfruit Orchard](../../docs/art/scenes/expedition-orchard/scene.json)
(X 640) and [Hollow Sluice](../../docs/art/scenes/expedition-sluice/scene.json)
(X 320). Both sample scene time zero including the per-layer offsets.
The [Traveller](../../docs/art/studies/traveller-refinish/README.md)
stands at screen X 264 or 287 on floor Y 256, anchored at (32, 56). All
24 idle cells use the existing 100 ms durations. These are 640 × 360 art
studies. The game reserves the bottom 54 rows for its HUD. Scenery stays
still. Patrols, combat, camera travel and other poses are outside the test.

1. **Pixel** composites the committed PNGs in scene order.
2. **Direct export** runs the same Lua with [a recording canvas](record.lua).
   It emits SVG paths before rasterization. Lines have round caps,
   filled polygons include their edges, outlines use expanded strokes and
   rectangular cuts use clip paths. Palette pixels and grid stamps become
   squares. Overlapping translucent shapes can build up more opacity than
   Pixelaite's palette overwrite. Expect some changes to thin lines.
3. **Redrawn** uses [in-memory substitutions](build.py) at specific
   drawing functions. The branch sweep drives bark ribbons, the arch
   dimensions drive arcs and wedges, and selected [stamps](stamps.lua)
   become curves at the original anchors. The fruit, grasses, roots,
   shutter, wheel, water and shafts of light also get local changes.
   Distant trees, parts of the moss and several small effects still
   contain visible squares. These hooks depend on the exact study code.
   A maintained backend would need explicit drawing interfaces.

The large arch reads cleanly at 2×. The trunk loses fine grain but its
violet vein becomes easier to follow. The direct export leaves a square
face beside a smooth mantle. Redrawing the face and collar restores a
clear eye and silhouette. The new hands are very round and the grass
more regular. Those details and moving outlines deserve another art pass
before choosing a style.

## Evidence

A text scan of 24 scene layouts finds 225 distinct images with 224 paired
Lua sources. The remaining sunset has a [canvas generator](../../docs/art/scenes/meridian-gateway/backdrop.html).
189 scripts mention pixel or grid calls, 157 mention path, line, polygon
or ellipse/circle calls, 22 mention outline and 20 mention pixel reads,
transforms, flood or similar operations. Groups overlap. This scan excludes
shared helper internals and cannot estimate redraw time by itself.

The tree made 304,470 individual pixel writes in 333,507 drawing operations
including the whole offscreen extent. The replacement uses 14,324 operations.
The iris went from 67,805 to 7,274. Those are recorder counts before SVG
batching, not GPU draw counts.

| Scene | Direct SVG | Redrawn SVG | Direct bake | Redrawn bake |
| --- | ---: | ---: | ---: | ---: |
| Orchard | 16.99 MiB | 4.94 MiB | 2.77 s | 0.60 s |
| Sluice | 6.52 MiB | 3.86 MiB | 0.71 s | 0.43 s |

Files include the first idle pose. Bake times cover one desktop Chromium
run per environment at 1920 × 1080, including data transfer, SVG decode,
drawing and PNG encoding. The character is baked separately. These timings
measure the offline tool. They say little about game frame time.

[Landscape loading](../../cmd/game/expedition_art.go) shares textures
across placements and rooms and uploads all clip frames. Counting the 21
unique strips in these two rooms once gives this RGBA8 estimate.

| Uncompressed scenery | 1× | 2× | 3× |
| --- | ---: | ---: | ---: |
| All layers and frames | 68.67 MiB | 274.69 MiB | 618.05 MiB |
| Falls alone | 15.82 MiB | 63.28 MiB | 142.38 MiB |
| Violet current alone | 15.23 MiB | 60.94 MiB | 137.11 MiB |
| Water surface alone | 15.23 MiB | 60.94 MiB | 137.11 MiB |

This extrapolates native bounds, with no atlas padding, mipmaps, extra
copies, actors or UI. Actual device residency is unmeasured. Trimming
transparent borders per frame on the falls and current reduces their
combined hypothetical 3× cost from 279.49 to 32.01 MiB. Keep each crop's
offset for placement. The opaque lake still needs a different treatment,
such as a static base with animated highlights.

## Cost and recommendation

| Work | Difficulty | Main driver |
| --- | --- | --- |
| Keep the existing Lua scene layouts and pose clocks | Low | Placement and timing already work independently of the canvas |
| Generalize the SVG exporter | Medium | Define erasure, alpha, outlines and unsupported pixel reads, add deterministic comparisons |
| Redraw the full catalogue | High | Each bespoke texture algorithm or grid needs art judgment, including consistency across animation and gear |
| Present sharper world art in the game | Medium to high | Separate texture and logical dimensions, clip at output scale, budget uploads and test camera motion |
| Render the whole catalogue as live paths | High and unmeasured | Many thousands of paths even after the redraw, plus clipping and translucent layers |

I would budget **one to two developer weeks** for a bounded PC pilot with
one scrolling room, one moving character, a 2× asset pack and profiling,
assuming reuse of these studies and no new art direction. That is a planning
estimate. Production art, all combat clips, tools for the full catalogue,
Switch profiling and sign-off are additional work. Two stills give too little
evidence for a reliable full migration schedule.

Start with vector source for the landmarks and character shapes that
benefit most. Bake selected layers and trimmed frames offline. Keep the
640 × 360 logical coordinates for physics, anchors and inputs. The current
[Layout and final scaling](../../cmd/game/main.go) enlarge a completed
low-resolution frame. A sharper world needs a higher-resolution render
target, a separate HUD pass and explicit logical sizes in the
[scene loader](../../internal/scenestudy/scene.go). Preserve camera rounding
and guard the world/HUD boundary. Compare a scrolling run, landing and
attack at 1×, 2× and 3× for foot contact, shimmer and readability. Measure
upload time, peak texture memory and frame times on target hardware before
expanding the scope.
