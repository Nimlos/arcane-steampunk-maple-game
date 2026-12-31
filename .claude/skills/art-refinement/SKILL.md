---
name: art-refinement
description: Refine Arcane Steampunk pixel art and animation for new work or existing assets. Use for a Traveller-style redraw, monster-quality motion, or a gameplay-scale polish review of characters, gear, creatures, machines, props and scenery.
---

# Art refinement

Use the asset's own workflow for its brief, output and approvals. Apply this
pass when choosing the first pose and again on the rendered result. For
critique alone, identify the most useful correction and how to verify it.
Keep a still request still. Keep each subject's clips with its artist.

## Establish the comparison

Read the [style guide](../../../docs/art/style-guide.md) and inspect the
actual reference at 1×. Name the detail the player should notice first
and the action or material that makes this subject distinct.

- **New work.** Start from the brief and approved concept where available.
  Choose a nearby finished asset for scale, light and detail density. Block
  the silhouette in its scene. For motion, try the quiet pose and the most
  extended pose before carrying detail across the sheet.
- **Redraw.** Save a comparison from the current source, including the
  in-game version if it differs from the study. Identify the features that
  make it recognisable. Reuse the existing pose data and improve the drawing
  around it. Preserve canvas, anchors, layers, tags, frame durations, travel,
  contact areas and effect and sound timing unless the brief changes them.
  Keep proposed changes to movement or gameplay separate.

## Draw for the native view

Work in editable Pixelaite Lua. Translate a detailed portrait into a few
connected shapes. Check the outline against both bright and dark terrain.
Separate overlapping forms with negative space or a value change. Group
shadows under the top-left light. Reserve the strongest small accents for
the focal point. A highlight should follow the surface through the turn.
Remove isolated pixels that shimmer at normal speed. Respect the art lock
and keep local study colours out of registered assets.

| Subject | What to inspect at 1× |
| --- | --- |
| Character, weapon or gear | Keep the eye clear of the collar. Follow the grip, wrist and blade through crossings. Preview worn layers on the actual body in every pose. |
| Animal or machine | Make the load visible in the supporting limbs or mechanism. Separate the warning from the release even with effects hidden. Check both facings and the space a dodge needs. |
| Prop or building | Make the object's use visible in silhouette. Check pivots, doors, walkable edges and joins with neighbouring layers. Keep the route readable beside the Traveller. |
| Background or foreground | Group distant forms into quieter shapes. Check seams, parallax and occlusion at the camera extremes and between them. Keep landings visible through the whole loop. |

## Give motion weight

For moving subjects use the [motion guide](../../../assets/arcane/animation.md).
Establish support, anticipation, action and settle with the subject's own
rhythm. Trace the load through the body. Stagger attached parts from root to
tip, with a reason for each delay. Keep a rigid linkage connected at its
pivot. Watch for sliding feet with travel enabled and for a pop where the
loop closes or the next action starts. Check attacks without effects, then
with the actual release, impact and audio cues when available.

Choose the closest example for the problem at hand.

- [Traveller](../../../docs/art/studies/traveller-refinish/README.md).
  The collar frames the face. The two gold mantle tips trail the shoulders.
  The redraw kept the same sole pixels across 237 poses. For moving attacks
  see the [shared drawing and joint data](../../../docs/art/motion/refinish/README.md).
- [Dewclaws and Dormouse](../../../docs/production/monster-library/foragers/README.md).
  Compare the old and new gait at their own speeds. The raised pincer and
  folding leaf predict different responses. Their reach extends beyond the
  body contact box.
- [Buoybell](../../../docs/art/studies/buoybell/buoybell.lua).
  The feet brace, the clapper lifts and the bell compresses. The
  [pressure ring](../../../docs/production/monster-library/reef/reef.js)
  expands separately. Derive timing from the subject's brief.
- [Reef scenery](../../../docs/production/monster-library/reef/README.md).
  Rebuild the guide and play Buoybell at the ferry markers. Follow both
  edges of the pressure ring across the water. If bright reflections hide
  an edge, soften those streaks locally and check the strike again.

## Verify the result

Use the [sprite runner](../sprite/SKILL.md) and the asset workflow's lint.
For a tagged study inspect each changed clip with `<art> motion`. To inspect
the Traveller's stride from a worktree under `.worktrees/`, run this command.

```sh
study=docs/art/studies/traveller-refinish/traveller.lua
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" motion "$study" Run \
  --floor 56 --travel 1 --out /tmp/traveller-refinement-run.png
```

Use the actual floor and displacement per pose for the subject. Watch a full
cycle at normal speed in the 640 × 360 scene. Enlarge only to diagnose a
problem. For a redraw, align the old and new versions on the same anchor
and compare equivalent moments. Check the first and last frames, contact,
recovery, clipping and any transition into another clip. A sheet alone
cannot verify playback.

Fix the most distracting discrepancy and recheck in context. Report the
visible improvement, what stayed fixed and any checks still outstanding.
For an owner preview use the [private desk](../../../docs/production/art-previews.md)
or Monster Library within the existing review scope. Keep studies separate
from live replacements until integration is requested.
