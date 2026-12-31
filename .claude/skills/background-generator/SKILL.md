---
name: background-generator
description: Generate or revise layered aetherpunk pixel backgrounds for this side-scroller from an area name or description. Use for area backdrops, district views and parallax scenery.
---

# Background generator

An area name is enough. Turn it into an original side-on view, author the pixelaite scene, render it, and show the result. Carry through any supplied elevation, time, weather, landmarks or reference images. Infer the rest from the area and briefly identify your interpretation when delivering the preview.

## Place the camera

Read `docs/art/style-guide.md` and the world and art direction in `docs/vision.md`. Pick one silhouette that makes the named place recognizable, then one smaller detail that shows how people use it. See `tools/pixelaite/CLAUDE.md` for the drawing API.

- In an affluent upper district, look across open sky between spires, generous landings and transit halls. Strong sunlight can catch a brass fitting. A distant koi ferry can explain why a quay stands so high.
- In a poorer lower district of the same city, frame the air beneath those docks. Show their undersides in elevation through brackets, suspended homes, shared service lines or a glimpse of sky between supports. Warm windows, mended awnings or laundry can suggest ordinary life. Poverty says nothing about corruption.
- For related views, repeat a recognizable landmark at its new height relative to the camera. Elevation changes the visible architecture and the amount of sky. The prompt sets the hour and weather independently.
- For a frontier area, let the local landform or vegetation lead. A small outpost, exposed mana seam or nature-inspired machine can establish the world where it belongs. Give interiors their own enclosing silhouette. Use city tiers only where the area calls for them.

Keep the camera orthographic. Build depth with overlap, scale and contrast. Establish large shapes and a few value steps, then use finer pixel clusters for details such as mullions, pipe fittings and roof trim. Where machinery exposes its power supply, dark-purple liquid mana has a visible path through glass and metal fittings. Keep the player-height band calm enough for a 48 px warrior. Leave actors, collision surfaces, interactive props and HUD to their own layers outside this background.

For new art and revisions apply [art refinement](../art-refinement/SKILL.md) at gameplay scale. Check depth and contrast while scrolling behind the playable route.

## Draw and render

Work from the repository root. For a study, make a distinct temporary directory named for the area and keep its editable `sprite.lua` with the PNGs. Honor a requested destination. The project art lock and approved concepts are maintained through art direction.

The camera shows 640×360 pixels. Use the requested area width and height in screens. Default to three screens wide for a traversable area and one screen high unless the brief calls for vertical travel. Use one screen in both directions for a single view. Camera travel is `(screens_wide - 1) * 640` horizontally and `(screens_high - 1) * 360` vertically. Add each layer's share of that travel to the viewport size on each axis.

| Lua layer | Contents | Share of camera travel | Size for 2 screens wide × 5 high |
| --- | --- | ---: | ---: |
| sky | Opaque atmosphere or interior base | 0% | 640×360 |
| far | Distant terrain, skyline or far wall over transparency | 25% | 800×720 |
| near | Architecture or terrain behind the play area over transparency | 50% | 960×1080 |

Draw one frame on a pixelaite canvas the size of the near layer. Use `require("palette")`. Create the three layers back to front with `s:layer(name)`, then `return s`. Start each layer at the top-left origin and draw within its dimensions. The exporter crops to those dimensions and saves native pixels. Single-screen studies can also use an existing 320×180 source, which the exporter doubles with nearest-neighbor sampling. Keep experimental atmosphere colors local to the study.

Compose a continuous view along the route. In a tall area, consider how landmarks enter the view during a climb or descent. A long lift shaft or set of dock supports can connect floors across several screens. Keep connected details such as pipe fittings on the same plane and let gaps between structures reveal the scenery behind them.

Render the source with the project's Python environment. In a factory worktree use the main checkout's Python and set `PIXELAITE_PX` to its `tools/pixelaite/px/px.lua`.

```sh
.venv/bin/python .claude/skills/background-generator/scripts/render.py /path/to/area/sprite.lua --screens 2 --screens-high 5
```

Open the 640×360 `preview.png` at the top-left camera position. For a scrolling area, check `preview-middle.png` at the center and `preview-end.png` at the opposite edge. When both axes scroll, check `preview-top-right.png` and `preview-bottom-left.png` as well. Check that the place stays recognizable, the layers cover the camera at all positions, and the player reads against the scenery. Revise and rerender as needed. Show the previews relevant to the route and link the folder with `sky.png`, `far.png`, `near.png` and the editable Lua source.

## Share previews with the owner

In an interactive studio session, publish the relevant camera views
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
