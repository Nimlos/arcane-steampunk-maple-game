---
name: scene-compositor
description: Assemble or adjust a side-scrolling scene from existing pixel art. Use for placing assets, depth, camera parallax, atmosphere, occlusion and offline scene review against approved concepts.
---

# Scene compositor

For factory assembly use an `implementer:compositor` card with the inventory
and owner review described in [the factory guide](../../../factory/README.md#running-a-compositor-card).
The following workflow is for interactive assembly and owner review.

Work in the project's isolated worktree. Read the brief, the style guide,
and the relevant map or study notes. Find reusable PNG layers under
`docs/art/studies`, `assets/sprites`, `assets/gear`, `assets/golden` and
`docs/art/scenes`. Check their dimensions, transparent padding and ground
anchors. Preserve the art lock and the source drawings.

Use [the scene format](../../../docs/art/scenes/README.md) and
`docs/art/scenes/meridian-gateway/scene.json` as a working example.
Edit a scene definition instead of embedding coordinates in the renderer.
Match the supplied map's camera, route and floor. For a study, state any
provisional framing. Establish a common ground line, then place layers
from far to near. Align a sprite by subtracting its scaled local anchor
from the desired world coordinate. For an animated strip, set the animation tag and confirm its frames and
durations in the gallery. Check the starting pose, extremes and loop seam.
Preserve static placement when the animation moves only part of a sprite.

Judge size, contrast, occlusion and camera movement together. For example,
the distant Meridian ferry crosses behind a pillar at 65% scale and 78%
opacity. Pick values for the actual scene. Check the floor against a 48 px
traveller, keep landings legible, and inspect both sides of any camera pan.
A layout preview cannot establish collision or reachability.

For human NPCs, apply the [in-scene checks](../../../docs/art/style-guide.md#human-npcs).
Use the approved layers at their intended scale. Check the Traveller beside
each NPC, hands against shared props, and support at seats and counters.
Return drawing corrections to the assigned artist.

From the worktree root, substitute the desired scene path below.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
"$main/.venv/bin/python" tools/art/scene.py docs/art/scenes/meridian-gateway/scene.json --html /tmp/scene.html --png /tmp/scene.png
```

Open the PNG and review the offline page at 1×. Compare with the registered
target, toggle overlapping layers and check parallax at the camera extremes.
When revising an existing layout, keep a before frame for comparison.
Re-render any saved layout to verify the changes. Publish the interactive preview
and share findings and any missing assets. The gallery discovers saved scenes via `make -s gallery`.

Before production assembly, verify each input against the approved inventory,
including source path, dimensions, timing and anchor. If an asset is missing or
needs redrawing, return a specific finding to its artist. Keep temporary guides
in layout studies only. Assemble approved art without painting replacements.
Compare the saved scene against the original concept at native scale with the
HUD area reserved. Record layer origins, scroll ratios and timing. Obtain owner
approval before handing the scene definition and preview to integration.

## Share previews with the owner

In an interactive studio session, publish the interactive scene with its native PNG cover
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
