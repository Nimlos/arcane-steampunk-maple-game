# First Crossing · technical director brief

**Goal for [epic #88](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/88).**
Let the owner judge the approved traveller at gameplay scale, especially
whether the boots meet the floor and jumps feel as responsive as the box
playtest. Keep the existing expedition playable while the art is integrated.
This document proposes an implementation sequence. It adds no runtime code.

## Approved references

Use the [animation index and timing tables](README.md) and the [fourth
traveller outfit](../meridian-traveller/README.md). Preserve the narrow
silhouette, eight-pixel profile, short nose, ivory collar and indigo mantle.
Check the delayed cape and ponytail, forward knee bend and hand in front
of the satchel at 1×. The traveller has no assigned gender. Keep the
[character options](../../../studio-direction.md#characters-and-jobs) open.

The current strip supersedes the earlier character explorations (#59, #63)
and sword storyboard (#44) for this prototype. Keep the charge, release
and confirmed contact distinct. Use [Meridian Gateway](../../scenes/meridian-gateway/scene.json)
and the [koi](../aether-koi/) for the separate scene test (#67, #68).
The 336×189 scene has its own camera and composition. Test its layer
alignment separately from the 640×360 pumping station.

## First implementation · movement only

1. **Keep a comparison build.** Add an opt-in traveller view in
   [cmd/game](../../../../cmd/game/main.go). Keep the box renderer as the
   default through the early playtests. Use identical input and map data.
2. **Prepare the art offline.** Use the deterministic [Lua](traveller.lua)
   and [render](traveller.png). Export frame rectangles, tag ranges and
   durations together. The 9,920×64 source strip includes comparison art.
   Pack the needed 64×64 frames into a compact grid before upload. For
   example, the first 67 frames fit in a 512×576 grid of eight columns.
   Cache images at load. Keep Lua, Python and browser tooling out of the
   game loop. Test the packaged Mac build away from the checkout.
3. **Advance once per simulation tick.** After `World.Step` in Update,
   read the [player state](../../../../internal/sim/sim.go) and movement
   command. Retain the last nonzero facing. Accumulate elapsed time at
   60 ticks/s without rounding each tick to 16 ms. Draw reads the chosen
   frame. A second draw of one tick should produce the same pose.
4. **Anchor at the feet.** Put local (32,56) at
   `(pixels(p.X)-camX, pixels(p.Y)-camY)`. Mirror around that anchor.
   Keep the existing 24×48 collision body and camera. The outermost planted
   sole is local y55. Cloth, hands and effects can extend beyond the box.
   Use the existing whole-number display scaling.
5. **Choose locomotion from actual travel.** Current
   [tuning](../../../../data/tuning.json) gives 512 units/tick ÷ 256 units/px
   × 60 ticks/s = 120 px/s. Use Run at that speed (72 px in 600 ms).
   Reserve Walk for slower travel (36 px in 840 ms). A stationary player
   pushing into a wall should settle into Idle. Exclude knockback and
   teleportation from stride distance. Clear stale state on respawn.

Use the [airborne notes](README.md#technical-director-handoff) for rising,
apex, descending and grounded transitions. Preserve the existing jump on
the input tick. Try the anticipation during early ascent and shorten it if
needed. The 117 ms preparation and 300 ms landing hold are preview timings.
A ledge drop starts in Fall. A ceiling collision cannot trigger Land.
Allow fresh movement or jumping to interrupt landing recovery.

## Subsequent work · contact and combat

- Use `World.HitBy` for one Hurt reaction per surviving contact. Check
  defeat and respawn first. The simulation already owns the shove and
  60 ticks of contact protection. Keep the traveller opaque. Anchor optional
  Splatter at contact. Guard illustrates the facial expression during recovery.
- [Basic combat #75](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/75)
  and [feedback #76](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/76)
  need actual hit events. The current RemoveNearest command is a debug aid.
  Show Impact and monster Recoil only for confirmed hits. Check hit and miss
  at the same range boundary in both directions. The moth is a visual sample,
  with no assigned monster stats or spawn.
- For [skill choice #78](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/78),
  bind HeavyStrike to one target and **PalmWave** to the sweeping skill.
  Preserve the open palm and expanding violet-and-gold fronts. Use
  [palm-wave.lua](palm-wave.lua) at offset (−24,−16) for poses 1–14.
  Mirror the entire effect around the same foot anchor. The wave can play
  on a miss. Trigger reactions only for targets the simulation confirms.
  Test two nearby survivors pursuing and one untouched monster roaming,
  as specified in [progression](../../../design/progression.md).
  The archived crescent grants no extra skill.

## Evidence for review

- Replay the same movement commands with art off and on. Compare player
  coordinates, vertical speed, grounding, HP and respawn ticks. Check
  consecutive jumps, a blocked ceiling, a ledge drop and a direction change.
- Capture both directions at 640×360 with collision outlines available.
  Inspect toe slip, camera edges, platform landings and return to idle.
  Record machine, revision, frame times and allocations against the box build.
- Repeat the [Mac controller route #91](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/91)
  and record the owner's verdict. Keep the original movement test independent
  of combat, scene art and the later illustrated pumping station review.
