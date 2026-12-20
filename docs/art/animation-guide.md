# Pixel animation for play

**Draft for review · 19 December 2026** · [Traveller audit](studies/first-crossing-motion/audit.md)

Start each action with a question a player can answer at 640×360. Which foot
carries the weight? Can I jump again? Did the palm connect? Which creature
will chase me? Watch at game speed before judging individual drawings.

The [style guide](style-guide.md) governs appearance. The
[movement](../design/movement-and-world-navigation.md) and
[combat](../design/combat.md) documents govern play. The following advice
proposes ways to animate those decisions. New timings, control restrictions
and changes to the art lock still need a separate decision.

## Plan the motion

1. **Block the action in silhouette.** Draw the starting pose, the furthest
   preparation, contact or maximum extension, and the return. Check those
   poses against the floor and a nearby opponent. Separate fist from face
   and front boot from rear boot where the action depends on them.
2. **Trace the weight.** Mark the planted point and the hips. Lower the hips
   as a knee takes weight. Extend through the hip and shoulder before the
   hand finishes a punch. Trace the free ankle, wrist and weapon tip in arcs.
   Change the spacing between successive positions to show acceleration.
3. **Choose what to hold.** Spend time where a player needs to see intent
   or consequence. Cross the fastest gap in fewer drawings. Add a passing
   pose when the direction becomes ambiguous. Test a brief curved smear
   along the striking path if the eye loses a fast hand or weapon.
4. **Add detail from the body outward.** Keep the collar on the shoulder.
   Let the middle fold respond next and the hem last. A ponytail can settle
   while the body is already still. A rigid buckle or weapon grip should
   stay attached throughout. Check for a hand disappearing behind a bag or
   a swapped layer at a turn.
5. **Clean the pixels.** Keep apparent volume through compression and
   extension. Redraw knees and elbows at bends. For a breath smaller than a
   pixel, try shifting an edge shade within the palette while the outline
   holds. Inspect isolated highlights that blink during movement. Check
   part anchors at integer scale, including the mirrored facing.

For the drawing workflow, floor inspection and overlay commands, use
[Reviewing a moving sprite](../../assets/arcane/animation.md). The
[First Crossing study](studies/first-crossing-motion/README.md) provides
worked examples for a roughly 48 px traveller.

## Time the action in the game

Record the canvas, anchor, facing, contact landmarks, source durations,
input tick, simulation event and first tick on which the next action can
take over. Number poses from 1 within each action and ticks from 0 at the
input. At 60 ticks per second, tick 8 is about 133 ms after tick 0.
A drawing can stay on screen for several ticks. Drawing the same tick
twice should leave the pose unchanged.

Use **distance** for a steady gait, **physical state** for airborne
transitions, **confirmed events** for impacts and **elapsed time** for
breathing or settling. A preview loop can include an extra pause for
inspection. Give it a separate label so it cannot quietly become input lag.

### Movement

| Action | What to draw | What to check in play |
|---|---|---|
| Idle | A quiet breath with a delayed hem and ponytail | Boots stay put through the wrap. The stance still reads with the cape hidden. |
| Walk | Heel meets floor, knee absorbs weight, free leg passes, body rises onto the toe | One foot supports the body throughout. Opposite arm and leg advance together. |
| Run | Forward lean, compression, push-off and a short flight | Both feet clear the ground in flight. The next boot takes weight where the stride predicts. |
| Start, stop and reverse | Shift weight over the new support and let loose items follow | Try short taps, a wall and a turn mid-stride. A change of direction should register immediately. Look for an instant flip of the whole cape. |
| Jump and fall | Extend at push-off, tuck near the crest, then reach for the ground | Movement starts on accepted input. A ledge drop starts in Fall. A ceiling hit cannot trigger a landing. |
| Land | Bend the knees under the hips, then let the cloth settle | Start on actual ground contact. Test neutral, held movement and an immediate second jump. Preserve permitted interruptions. |

For a stride of 72 px at 150 px/s, one loop takes 480 ms. Twelve evenly
spaced poses advance every 6 px, averaging 2.4 ticks per drawing. Carry
fractional progress between updates. Rounding each hold to two or three
ticks throughout would change the distance covered per cycle.

Track the **same toe** against a floor landmark. With a moving camera, add
camera displacement back to the screen coordinate. Check both the contact
poses and the intervening ticks. A held cel can drift slightly and reset
when the next drawing appears. A planted foot travelling steadily with
the whole character calls for a different correction. Exclude knockback,
teleports and respawns from stride progress. Keep the supporting leg in
phase across a walk/run change.

### Combat and reactions

- **Preparation.** Show an accepted command immediately. Give an enemy's
  dangerous move a distinct warning the player can act on. Differentiate a
  quick palm, a rising fist and an outward wave with stance and direction.
- **Contact.** Mark the intended contact pose in both body and effect.
  Inspect every tick leading into it. If a short wind-up loses a key pose,
  redistribute repeated holds first. Keep the simulation's actual hit or
  miss tick, including late hits. Test stationary, moving and airborne attacks.
- **Hit and miss.** Separate the gesture from its result. A cast can travel
  through empty space. A target flash, recoil and damage cue require a hit.
  Test the last reachable and first unreachable position in both facings.
  Check small enemies below fist height and a group with one bystander.
- **Recovery.** Let the arm overshoot and the cloth settle. Check the first
  legal follow-up, a held attack and a return to locomotion. A planted
  stationary attack needs a separate review while the actor is travelling.
- **Hitstop.** Treat a brief pause on impact as an optional gameplay
  experiment. Compare against zero at equal input timing. Define which
  actors, clocks and queued inputs pause before trying it. Avoid adding a
  separate pause per target in a crowd. Check that the warning, target and
  next legal action stay readable. No pause length is prescribed here.
- **Hurt.** Give the first recoil a readable direction. Test contact while
  jumping, protection, defeat and respawn. The traveller remains opaque.
  Turning personal effects down should preserve the body and confirmed hit.

### Creatures

Choose the support and timing from the animal's anatomy. Trace the Dewclaw's
feet through patrol, turn, pursuit and recoil. A hovering creature can use
its thorax as the reference while the wings fold and accelerate. Keep a
warning distinct from an idle flourish. For the playtest, verify that
brushing past a roaming creature leaves it roaming, a surviving target
pursues after a hit, and an untouched neighbour carries on. Hold defeat
until respawn and clear the previous reaction on return.

## Review a candidate

1. Replay identical inputs against the baseline. At **1× speed, 640×360**,
   identify the action, its direction and its outcome with the HUD present.
   Repeat facing left and right. Check a quiet area and a busy encounter.
2. At **¼ speed**, follow one feature per pass through a loop or interruption.
   Then step one tick at a time around takeoff, reversal, impact and recovery.
   Compare the body alone with effects at 0%, 30% and 100% where supported.
3. Check simulation traces for unchanged position, grounding, targets, HP,
   cooldown and next legal input when evaluating visual changes. Explain
   any omitted drawing by its role. Intentionally skipping a settle on a
   new command can be the right result.
4. Record the revision, device, tuning, input sequence, tick, expected result,
   observation and remaining question. Separate measured defects from taste.
   Use [the review desk](../production/art-previews.md) for art approvals.
   A scripted replay leaves controller feel and handheld readability open.

## Further reading

- [Raymond Schlitter on human walk cycles](https://www.slynyrd.com/blog/2024/5/24/pixelblog-50-human-walk-cycle)
  compares key poses at different drawing counts.
  [Manning Krull](https://manningkrull.com/__pixel-art/walking.php) traces a single foot.
- [Saint11 on timing](https://saint11.art/pixel_art_articles/article3/)
  demonstrates compression and extension.
  [AdamCYounis on subpixel animation](https://www.youtube.com/watch?v=cs1Gp61yafQ)
  demonstrates small changes within a pixel grid.
- [The 12 principles in games](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
  covers responsive anticipation, overlapping action and interruption.
  [Schlitter on melee](https://www.slynyrd.com/blog/2018/9/8/pixelblog-9-melee-attacks)
  shows the silhouette and timing of a side-view strike.
- [Motion Twin's interview](https://80.lv/articles/interview-with-the-developers-of-dead-cells)
  describes combining sound, effects and a pause on critical hits.
  [Sakurai on hitstop](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
  explains the cost of pauses when many targets are hit.
