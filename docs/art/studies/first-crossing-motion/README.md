# First Crossing motion

Direct animation of frame **4**, **First crossing**, in
`docs/art/studies/meridian-traveller/traveller.lua` and `traveller.png`.
The companion `moth.lua` and `moth.png` are a separate enemy study.
The traveller PNG is one transparent **7872×64** horizontal strip of **123 64×64** frames.
Right facing throughout; stationary local anchor **(32,56)**; y55 is the last
occupied foot row. No scenery, weapon or added equipment.

## Playback

Ranges are one-based and inclusive. Idle, Walk and Run loop. Play StartJump, Jump, Fall and Land in sequence once.

| Tag | Strip frames | Duration per frame | Duration | Host displacement |
| --- | --- | --- | --- | --- |
| Idle | 1–24 | 100 ms | 2400 ms | None |
| Walk | 25–36 | 70 ms | 840 ms | +3 px/frame; +36 px/stride |
| Run | 37–48 | 50 ms | 600 ms | +6 px/frame, +72 px/stride |
| StartJump | 49–51 | 33, 50, 34 ms | 117 ms | Feet planted |
| Jump | 52–57 | 50, 50, 50, 67, 66, 67 ms | 350 ms | Rise |
| Fall | 58–62 | 67, 66, 67, 67, 66 ms | 333 ms | Descend |
| Land | 63–67 | 50, 50, 67, 83, 300 ms | 550 ms | Feet planted |
| BasicAttack | 68–79 | 33, 33, 50, 34, 50, 33, 34, 33, 50, 50, 50, 50 ms | 500 ms | Stationary |
| Impact | 80–84 | 50, 33, 34, 33, 50 ms | 200 ms | Overlay |
| Hurt | 85–94 | 33, 34, 50, 50, 33, 50, 50, 67, 66, 67 ms | 500 ms | Host applies shove |
| Guard | 95–99 | 100 ms | 500 ms | Idle expression study |
| Splatter | 100–107 | 50 ms | 400 ms | Optional contact overlay |
| HeavyStrike | 108–123 | See Lua timing table | 800 ms | Stationary |

Host walking speed is 42.857142857 px/s. Walk contains two six-frame steps,
18 px per step. Do not duplicate the endpoint or pause at a tag boundary.
The Lua supplies all frame durations and all thirteen tags for offline gallery playback.

## Heavy Strike study 5

The traveller gathers aether around a closed fist and sinks into a crouch.
The uppercut connects on pose 7 and reaches overhead on poses 9–10.
The arm lowers as the cape settles. The hips travel six
pixels from the crouch to full extension. The front toe stays planted
at x46 as the rear boot lifts, then the knees absorb the return. The same Lantern Moth stands in for both strikes. The preview
uses upward recoil to show the uppercut. Attack speed, recoil and
timing are visual proposals. This study leaves game damage and physics unchanged.

| Action | First contact | Duration |
| --- | --- | --- |
| BasicAttack | Pose 5 at 150 ms | 500 ms |
| HeavyStrike | Pose 7 at 300 ms | 800 ms |

Render `heavy-aether.lua` as a separate strip of fourteen 96×96 frames.
Place its top left 16 pixels above and left of the traveller canvas.
Play Charge (1–6) with poses 1–6, even on a miss. On contact, play Burst
(7–14) with poses 7–14, centred at local (53,23) on the traveller canvas.
Leave the last two recovery poses clear. The preview pauses for 450 ms
between repetitions. The traveller returns to the first idle pose.

## Contact reaction study 3

The left-facing lantern moth is provisional wildlife for this scene. In
`moth.png`, play Hover (1–8, 67 ms each) in a loop. The thorax is at (32,32).
On palm contact play Recoil (9–16, 350 ms total) once. The eye closes and
the wings fold before the moth regains height. The first five poses match
the traveller's Impact timing. Its pursuit path and remaining health are
illustrative. This is a flying stand-in for reviewing a chest-height hit.

Play Hurt once when the traveller takes contact damage from the right.
The traveller recoils, lifts the front boot and regains balance.
The scene applies ordinary contact damage (10 of 100 HP) and moves the traveller
back 1.5 px per tick for 12 ticks, matching the current no-input simulation
on level ground. The last 300 ms show recovery in place. The clip does
not define a movement lock or the duration of contact protection.

The eye squeezes shut for 200 ms before the traveller scowls through
recovery. Guard shows that expression on idle poses for the remaining
500 ms. For moving play, apply the expression to the active pose.
The traveller stays fully opaque for all 60 ticks of contact protection.
The wince keeps the original mouth and jaw aligned over the collar.

Splatter plays once at the original contact position. Align its (36,26)
with the point of contact and keep it independent of the traveller's
knockback and opacity. The preview's Blood control hides this layer.

The offline scene repeats a scripted exchange. The player health bar stays
visible and the moth's appears on the first hit. No combat code changes.

## Basic attack study 1

The traveller steps into a short palm strike. The rear toe stays planted
while the front boot steps forward. The cape follows the shoulder through
the strike and settles as the traveller returns to the first idle pose.

For a hit, overlay Impact at the same origin as BasicAttack during poses
5–9. The first spark is at local (55,22), 150 ms after the action starts.
For a miss, play BasicAttack alone. The preview uses a floating practice
target and adds a 450 ms pause between repetitions for review.

This is a stationary visual proposal. The unarmed gesture, contact time
and reach are open for review. The study leaves gameplay timing, damage,
collision checks and equipment unchanged.

## Approved airborne study (revision 2)

StartJump lowers the hips and draws the arms back before the legs extend.
The front boot stays planted as the rear heel lifts. The preview shows idle
for 183 ms before these three poses so the full transition is visible.
The 117 ms anticipation is a visual timing study. The simulation still starts
a jump on the input tick.

After push-off, the preview uses the level-ground trajectory from `data/tuning.json` and
`internal/sim/sim.go`. At 60 ticks per second, apply the initial upward velocity
of 1760 units per tick before gravity reduces it by 88 each tick. There are
256 units per pixel. The peak is about 72 pixels at ticks 20–21. Floor contact
returns at tick 41. Horizontal travel is either zero or 82 pixels at full speed.
The preview stops forward input on contact. It uses the same poses in both cases.

The cape trails low on ascent and lifts behind the shoulders during descent.
The leading boot holds its ground as the knees bend. The final pose matches
the first idle frame. Its 300 ms hold separates preview repetitions. These
timings describe a single flat-ground jump. Platform collisions and interrupted
landings would need game-driven transitions.

## Technical director handoff

Use revision 2 as the standard jump for both standing and moving starts.
The following integration plan is a proposal. This study adds no runtime code.

| Simulation event | Suggested playback |
| --- | --- |
| Jump accepted | Keep movement on the input tick. Try compressing StartJump into the first rising ticks. Skip poses if the feet appear to stick or the character snaps upward. |
| Rising (`VY < 0`) | Play Jump. Use pose 57 as the crest when upward speed approaches zero. |
| Descent begins | Enter Fall as vertical velocity turns positive. A ledge departure goes directly to Fall. Hold pose 62 on a long drop. |
| Ground contact | Enter Land on the first airborne-to-grounded tick, even on a higher platform. Let movement or another jump interrupt recovery. Omit the preview's 300 ms hold. |

Check grounding before interpreting velocity. A ceiling hit can also set
`VY` to zero. Frames 57–58 already cover the apex transition.

### Future horizontal variation

If playtests show a need for more contrast, compare an upright vertical
jump with a longer, flatter silhouette for fast horizontal travel. Lead
with the torso, extend the front leg and let the rear boot and cape trail.
Select a variant from actual horizontal displacement at takeoff and the
initial upward speed. Keep that choice through the arc so a nearly zero
vertical speed at the apex cannot switch the pose set. Keep the same foot
anchor and collision geometry. Thresholds and extra poses remain open.

Review a standing jump, a moving jump, a ledge drop, a low ceiling and
landings on higher and lower platforms. Check input response, boot contact
and the transition back to running at native scale.

## Run study

At 120 px/s the preview advances six pixels every 50 ms. The near boot lands
on pose 1 and the far boot on pose 7. Each landing starts a six-pose step.
With forward movement applied, the sole covers x38–44 for the first two
poses and rolls onto x44 for the next two. Both feet clear the ground for
the last two poses. The next landing repeats the pattern 36 pixels ahead.

The shoulders lean three pixels ahead of the hips and the head leads by four.
Both fists use the same skin and cuff colours. The sleeves carry the depth shading.
The rear knee leads the recovery while the boot hangs toe-down, then swings
under the hip before extending for contact. The near fist crosses in front of the
belt tools. The cape opens behind the shoulder with a delayed wave at the hem.

## Walk contacts and geometry

The following walk phases are relative to the Walk tag. The near leg uses
this order; the far leg uses the same drawings six phases later. The ankle x
is a local coordinate, not root movement. Rightward host movement cancels the
3 px backward change through each six-frame stance.

| Walk phase | Near ankle x | Near action | Far action |
| --- | --- | --- | --- |
| 1 | 40 | Heel contact, y55 | Last toe contact |
| 2 | 37 | Flat support, down | Heel lifts, toe trails |
| 3 | 34 | Flat support, passing | Low passing foot |
| 4 | 31 | Flat support, rise | Forward extension |
| 5 | 28 | Heel rises, toe planted | Foot approaches ground |
| 6 | 25 | Toe support, heel raised | Heel leads into contact |
| 7 | 22 | Last toe contact | Heel contact, y55 |
| 8 | 24 | Heel lifts, toe trails | Flat support, down |
| 9 | 28 | Low passing foot | Flat support, passing |
| 10 | 33 | Forward extension | Flat support, rise |
| 11 | 37 | Foot approaches ground | Heel rises, toe planted |
| 12 | 40 | Heel leads into contact | Toe support, heel raised |

Near support occupies strip frames 25–31. Far support occupies 31–36 and 25.
Near heel contacts at x38 in phase 1. After host translation, flat support
stays at world-relative x38–44 in phases 2–4, then contracts toward the fixed
toe at x44 during phases 5–7. Far support repeats this 18 px farther forward.
Both boots touch at each heel strike. The swinging toe clears the floor by one pixel during passing. There is no airborne-body phase.

Knees, shins, heels, sleeves and forearms are rebuilt as tapered polygons in
each pose. No image warping or whole-character shifting is used. The far leg
has darker trousers and boots; arm swing opposes its corresponding leg.
The torso drops one pixel in phases 2 and 8 and rises one pixel in phases 5–6 and 11–12. The root stays fixed.
The near arm stays in front of the satchel and vial, under the collar,
including the final recovery pose and the entire idle loop.
Idle keeps the rear knee at (31,40), ahead of the hip-to-ankle line, with relaxed arms. Both boot drawings remain
pixel-identical in all 24 frames. Breathing compresses the upper body by one
pixel. The hem and ponytail bob independently of the chest, one frame apart. The cape tip drifts two pixels either side of its rest position.
While walking, the upper fold follows the shoulder by one frame, the middle
by two and the hem by three. The tip opens and settles once per full stride.
The ponytail follows its own two-frame delay.
The vial pulses only its central highlight, preserving its tiny silhouette.

## Original idle and walk review

Inspected the attached `meridian-sunset-v2.png`, the approved four-pose PNG,
and golden body/coat PNGs at 1×. The approved fourth pose takes precedence over
the draft golden body's broader head and boots. The original idle and walk frames and the
Walk 12→1 boundary were inspected at 1×; enlarged contact poses supplemented
that review. The offline preview also shows the character in Meridian Gateway.

- **Profile and proportions:** the approved eight-row grid at local x31–38,
  y8–15 is reused verbatim, including its tiny shortened nose. Every frame's
  head grid was checked against pose 4, allowing only the intentional 0/1 px
  vertical body offset. Crown y8–9 and foot y55 retain the lean 47–48 px height.
  Chestnut ponytail, slim boots and narrow shoulders survive at gameplay scale.
- **Clothes:** the same indigo/iris mantle, ivory folded collar, violet stitch
  and brass pin remain. Idle folds the wind-swept cloth closer to the body;
  walking opens it behind the shoulder. The original torso, belt, collar and
  bag geometry are reused. The scene's richer textile detail stays simplified
  into the approved broad colour clusters; no insignia or armour is introduced.
- **Light and accessories:** warm upper-left hair/collar/brass highlights and
  the tiny purple vial preserve the scene's warm light with violet accents.
  The five-pixel shoulder bag and three-pixel vial frame retain their approved
  size. No scene lighting, external glow cloud or environmental object is baked in.

First render critique: the idle knees around (28,41)/(35,41) read too evenly
aligned, and the final toe-off heel around (23,53) looked too flat. The second
render offsets the far idle knee to (27,40) and raises the final support heel
one more pixel while keeping its toe at y55. Compared with the previous study,
this replaces a single held stride with a planted idle and articulated cycle;
the face and costume remain the same design.

Limitations: one-pixel breathing/cloth steps are intentionally held across
several idle frames. Near/far legs overlap briefly in passing poses. The floor
contact check assumes the specified host translation and flat ground; slopes,
turns, acceleration and transitions between tags are outside this study.

## Verification

Run from the workspace root; `<art>` means the exact factory runner command
supplied by the launcher:

```text
<art> study docs/art/studies/first-crossing-motion/traveller.lua
<art> lint
```

Rendered twice; final lint passed **4 assets, 17 studies**. Read-only checks
confirmed frame/tag counts and durations, the original 36 idle and walk head grids, fixed
idle boots, transparent margins, and no pixels on or below y56. Ground sole
pixels were inspected numerically with the +3 px/frame host translation;
flat support stays fixed and rolls onto the same toe. Offline Chromium playback and frame stepping passed at the study speed.
