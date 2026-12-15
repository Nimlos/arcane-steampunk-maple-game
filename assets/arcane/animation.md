# Reviewing a moving sprite

Start with the brief and the closest approved motion. For the playtest see
[First Crossing](../../docs/art/studies/first-crossing-motion/README.md).
Its measurements belong to that character. Preserve the subject's own anatomy,
weight and rhythm. For example, the Lantern Moth tucks its head as the wings fold.
It has no planted foot.

## Before adding detail

1. Note the canvas, anchor, facing, ground row, frame durations and what the
   host moves. Sketch the extremes, passing pose and recovery in silhouette.
   Check the size against the scene at 1×.
2. Draw anticipation, action and settle. Keep a jump's push-off grounded.
   Let the host supply the trajectory so a horizontal jump still works.
   Check the last pose against the next action, including loop boundaries.
3. Add follow-through from attachment to tip. A collar follows the shoulder.
   The middle and hem respond later. Watch the silhouette between extremes
   for a rigid cape, a detached ponytail or an instant reversal.
4. Add equipment and effects last. Keep the unlit actor readable on its own.

## Inspect the actual frames

Replace `<art>` with the supplied runner. Use these examples for tagged studies.
Use the normal worn preview for skeleton gear. The scratch sheets use Lua
layer creation order and one-based poses within each tag.

```sh
d=docs/art/studies/first-crossing-motion
<art> motion "$d/traveller.lua" Walk --floor 56 --travel 3 --out .tmp/walk.png
<art> motion "$d/traveller.lua" Run --floor 56 --travel 6 --scale 4 --out .tmp/run.png
<art> motion "$d/traveller.lua" BasicAttack --overlay "$d/traveller.lua" Impact --start 5 --out .tmp/hit.png
<art> motion "$d/traveller.lua" PalmWave --overlay "$d/palm-wave.lua" PalmWave --offset -24 -16 --out .tmp/wave.png
```

Open the sheet at 1× first. Repeat at 4× for joint, expression and overlap
questions. Read duration labels. Check every pose including recovery. A grid
shows spacing and registration. Playback evidence comes from the gallery.

- **Feet.** Floor is the first empty row below the soles. With constant host
  travel the tool adds displacement to occupied x positions on the row above.
  It flags pixels below the floor. Use it on the actor without loose effects.
  It sees all opaque pixels, so identify the same foot visually. Walk plants
  the heel at x38 on pose 1, then holds the toe at x44 on poses 2–6. Run has
  flight on 5–6 and 11–12. Trace the free ankle under a bent knee and forward.
  Watch for an oval pedalling path, a backward knee or a skating support foot.
- **Depth and expression.** Follow both hands through the belt, bag and vial
  crossings. Check consistent skin or glove ramps. Inspect the final pose for
  missing limbs. Check eye, mouth, chin and neck against the collar in recoil.
  Keep the approved traveller visible through Hurt. Invulnerability is gameplay.
- **Contact.** Check the gesture without light, then with the effect. Compare
  the origin to the hand, the first visible frame to contact and the tail to
  recovery. BasicAttack misses omit Impact. PalmWave still casts on a miss.
  The overlay check requires one effect frame per matching actor pose with
  equal durations. For independent clocks compare elapsed milliseconds instead.
  An aligned timeline alone cannot prove visual contact.

## Reuse the drawing mechanics

`local pose = require("arcane.pose")` loads three optional helpers.

- `pose.folds(samples, frame)` returns the previous three loop samples in
  order, wrapping before pose 1. Use for cloth on looping movement.
- `pose.bend(hx, hy, key)` returns a signed area. Positive means a forward
  knee for a right-facing upright leg in screen coordinates. Inspect a
  negative result in context. This diagnostic assumes the hip is above the ankle.
- `pose.leg(cel, near, hx, hy, key, floor, colours)` draws First Crossing
  trousers and boots. The key is `{ankleX, ankleY, kneeX, kneeY, roll}`.
  See the traveller's gait and stride tables for roll names and palette.
  The optional colours table remaps names such as `{hide="boot"}`.
  Use your own drawing for other proportions or costumes.
