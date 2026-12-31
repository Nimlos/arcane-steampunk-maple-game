---
name: foreground-generator
description: Draw native-resolution aetherpunk foreground art for the side-scroller from an area or object brief. Use for walkable platforms, docks, houses, bridges, stairs, and scenery at player depth.
---

# Foreground generator

Turn the brief into editable pixelaite Lua and transparent PNG layers. Read `docs/art/style-guide.md`, `tools/pixelaite/CLAUDE.md`, and the world and art direction in `docs/vision.md`. When given an area background or map, use its elevation, materials, dimensions, and landmarks.

## Establish the route

- Use the supplied map's world coordinates for floor tops, landing edges, doors, and ladders. For a study without a map, describe the intended route and treat jump gaps and heights as provisional. Collision, one-way behavior, and reachability are properties of the map and movement system.
- Give every intended landing a crisp horizontal top and a darker face beneath it. Keep the two ends of each platform visible. Set distracting braces, rails and props behind the takeoff and landing edges. A house roof reads as walkable when the map calls for it. Use subdued edge contrast for scenery close to the route.
- Draw in orthographic side elevation on the native pixel grid. Review against a 48 px player. Give the door, rail or window believable proportions relative to the player. Keep long platforms readable with broad shapes and restrained material detail.
- In the lower docks, use patched timber, shared supports and warm windows. In the upper docks, use open landings, maintained metalwork and the clear glass fittings of ferry infrastructure. Draw a visible path for purple liquid mana wherever the brief calls for exposed lift plumbing.

For new art and revisions apply [art refinement](../art-refinement/SKILL.md) at gameplay scale. Check the silhouette, usable edges and moving joints with the Traveller on the route.

## Draw and export

Use the area dimensions at 640×360 pixels per screen. For an individual piece use its own canvas. Foreground pieces scroll with the world camera on both axes at 100%. Align an area study to the map's top-left origin. Work in a separate study folder unless the user supplies a destination. Read the nearby `sprite` skill when the user requests a registered production asset.

Use `require("palette")` and draw one frame. Use the layers the brief needs in this draw order.

| Lua layer | Contents |
| --- | --- |
| `structures` | Houses, doorways, beams and props behind the player |
| `terrain` | Floors, platforms, bridge decks and their visible edges |
| `overhangs` | Pieces drawn over the player, such as a nearby door jamb or railing |

Render using the project's Python environment. In a factory worktree use the main checkout's Python and set `PIXELAITE_PX` to its `tools/pixelaite/px/px.lua`.

```sh
.venv/bin/python .claude/skills/foreground-generator/scripts/render.py /path/to/foreground/sprite.lua
```

The exporter saves the named layers and `preview.png`. For a scene preview, pass `--background` with the matching 640×360 background composite. Pass `--view X Y` with its camera position when reviewing farther into a map. To verify scale and occlusion, also pass `--player` with a transparent sprite at game scale and `--feet X Y` for its ground contact in world coordinates. Review the route at native size, revise the Lua, and show the preview with links to the source and layer PNGs.

## Share previews with the owner

In an interactive studio session, publish the route with the player in place
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
