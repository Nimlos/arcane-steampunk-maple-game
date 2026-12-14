# Scene layouts

A layout places static PNG layers in an offline study. The same renderer
powers the gallery preview and headless PNG export. It does not import art
into the game or change collision. Start from [Meridian Gateway](meridian-gateway/scene.json).

From a worktree root, run

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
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

| Layer field | Meaning |
|---|---|
| id | Unique label |
| image | Repository-relative static PNG in docs/art/scenes, docs/art/studies, assets/sprites, assets/gear or assets/golden. A strip is treated as one image. |
| x, y | Integer top-left pixel coordinates including transparent padding, −65536 to 65536. The canvas clips out-of-bounds pixels. |
| scale | Optional integer percent from 1 to 400, default 100. Nearest-neighbour sampling with rounded dimensions. |
| opacity | Optional integer percent from 0 to 100, default 100. |
| parallax | Optional integer percent from 0 to 400, default 100. X shifts by the rounded product of camera X and this fraction. Zero stays fixed. |
| shadows | Optional contact rectangles [local x, local y, width, height, "#rrggbbaa"] drawn just behind the image with its transform. |

**Save layout** downloads editable JSON. To adopt a change, inspect the
download, copy it over the intended scene definition and rerender. Visibility
toggles and the camera slider are inspection controls. **Save PNG** captures
the current view including those controls' effects. Headless export uses
camera zero and all layers visible. Use the same Chromium build for byte
comparisons. Different browser engines may round or encode pixels differently.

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
Reset restores the reviewed version.

The sunset, hills and flat platform are a temporary fixed guide. Open
[backdrop.html](meridian-gateway/backdrop.html) and save its canvas to
regenerate `sunset.png`. The canopy, platform and guide each span one screen.
Panning exposes their edges. Production scrolling needs wider artwork and
map anchors. The parallax values are exploratory.
