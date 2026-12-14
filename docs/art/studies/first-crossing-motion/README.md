# First Crossing motion

Direct animation of frame **4**, **First crossing**, in
`docs/art/studies/meridian-traveller/traveller.lua` and `traveller.png`.
Only `traveller.lua`, `traveller.png` and this README are delivered here.
The PNG is one transparent **3072×64** horizontal strip of **48 64×64** frames.
Right facing throughout; stationary local anchor **(32,56)**; y55 is the last
occupied foot row. No scenery, weapon or added equipment.

## Playback

Ranges are one-based and inclusive. Each tag loops independently.

| Tag | Strip frames | Duration per frame | Loop | Host displacement |
| --- | --- | --- | --- | --- |
| Idle | 1–24 | 100 ms | 2400 ms | None |
| Walk | 25–36 | 70 ms | 840 ms | +3 px/frame; +36 px/stride |
| Run | 37–48 | 50 ms | 600 ms | +6 px/frame, +72 px/stride |

Host walking speed is 42.857142857 px/s. Walk contains two six-frame steps,
18 px per step. Do not duplicate the endpoint or pause at a tag boundary.
The Lua supplies all frame durations and all three tags for offline gallery playback.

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
The walking arm swings in front of the satchel and vial, under the collar.
Idle uses an offset far knee and relaxed arms; both boot drawings remain
pixel-identical in all 24 frames. Breathing compresses the upper body by one
pixel. The hem and ponytail bob independently of the chest, one frame apart. The cape tip drifts two pixels either side of its rest position.
While walking, the upper fold follows the shoulder by one frame, the middle
by two and the hem by three. The tip opens and settles once per full stride.
The ponytail follows its own two-frame delay.
The vial pulses only its central highlight, preserving its tiny silhouette.

## Visual review

Inspected the attached `meridian-sunset-v2.png`, the approved four-pose PNG,
and golden body/coat PNGs at 1×. The approved fourth pose takes precedence over
the draft golden body's broader head and boots. All final frames and the
Walk 12→1 boundary were inspected at 1×; enlarged contact poses supplemented
that review. Host playback and in-scene checks remain with the factory.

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
confirmed frame/tag counts and durations, all 36 approved head grids, fixed
idle boots, transparent margins, and no pixels on or below y56. Ground sole
pixels were inspected numerically with the +3 px/frame host translation;
flat support stays fixed and rolls onto the same toe. Offline Chromium playback and frame stepping passed at the study speed.
