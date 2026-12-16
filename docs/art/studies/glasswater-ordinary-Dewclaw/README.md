# Ordinary Dewclaw — #143

Original Lua geometry for one organic creature; no integration, scenery, guides,
effects, or copied image pixels. Deliverables: [source](dewclaw.lua) and
[native transparent strip](dewclaw.png). Uses the unchanged shared palette.

## Geometry and target comparison

32 transparent 64×64 frames, laid left to right in a 2048×64 PNG. Foot anchor
(32,56), planted toes on row 55, no pixels below it. All frames stay inside the
unchanged contact bounds x22–41, y40–55 inclusive. Measured visible bounds:

| Pose | Left x | Right x | y | Size |
| --- | --- | --- | --- | --- |
| Idle / turn / hurt recovery | 22–40 | 23–41 | 41–55 | 19×15 |
| Patrol | 22–40 | 23–41 | 40–55 | 19×16 |
| Recoil / defeat | 22–40 | 23–41 | 45–55 | 19×11 |

Compared the supplied `dewclaw-ordinary-v1.png` with rendered motion sheets at
1×, and checked the actual PNGs in `../dewclaw-concept/`,
`../first-crossing-motion/`, and the golden body. The ordinary creature retains
the target's small open pincer, two raised bright eyes, warm crescent and violet
bead with a single pale glint. Idle left pose 1 has eye heads at x26–27 and
x29–30 on y46–47, separated by transparent column x28. Its claw mouth is open
at x22–25, y51. Right-facing highlights are redrawn on screen upper-left,
including the bead glint; lighting is not blindly mirrored.

Compared with the older B3 concept's 29–31 px height, this ordinary version is
15 px idle / 16 px stepping beside the 48 px traveller. The large curled bead
and detailed pincer are simplified to a short pointed bead and two tiny fingers,
as in the supplied ordinary target. No texture or extra machinery was added.
The target's broad rounded liquid is represented by a compact stepped contour;
its violet ramp is shared with the traveller. Dark outlines retain the small
shape, but bright reed highlights can compete with the eyes and brass, and violet
flowers can mask the bead's interior. Preserve a clear foreground lane during
integration; no scenery changes are included here.

## Playback contract for #144

Tags and frame numbers are one-based. Durations are stored as positive integer
milliseconds in Lua, rounding cumulative tick boundaries within each clip;
the host should use the tick counts below at 60 Hz.

| Tags | Left frames | Right frames | Durations in ticks | Playback |
| --- | --- | --- | --- | --- |
| `idle_left`, `idle_right` | 1 | 17 | 24 | Static planted loop |
| `patrol_left`, `patrol_right` | 2–9 | 18–25 | 2 each | Loop, 16 ticks |
| `turn_left`, `turn_right` | 10 | 26 | 30 | Stationary hold in destination facing |
| `hurt_left`, `hurt_right` | 11–13 | 27–29 | 4,4,4 | Once, 12 ticks |
| `defeat_left`, `defeat_right` | 14–16 | 30–32 | 4,8,30 | Once, then hold final |

Exported milliseconds in both facings: patrol 33,34,33,33,34,33,33,34
(267 ms total); idle 400; turn 500; hurt 67,66,67 (200 ms total);
defeat 67,133,500 (700 ms total). Boundary rounding differs from ideal 60 Hz
timing by at most one third of a millisecond. The patrol gallery loop is
one third of a millisecond longer than 16 ticks; integration should retain the
exact tick schedule above rather than accumulate that rounding. No separate overlays.

Patrol host travel is ±0.5 px/tick, or ±1 px per pose and ±8 px per loop.
Pursuit reuses patrol at double playback speed (one tick per pose), with host
travel ±1 px/tick. This preserves the same one-pixel pose displacement.
Host fractional movement should use consistent pixel snapping. Art is fixed to
its anchor; game position, collision bounds and tuning are untouched.

On turning, reverse direction immediately and select the destination-facing
`turn` tag for all 30 stationary ticks. Then enter its patrol pose 1. Contact
reuses the current idle/patrol art with no attack gesture or hit overlay.
Hurt immediately closes both eyes and flattens the bead for ticks 0–7, then
recovers to the exact idle drawing on ticks 8–11. The host supplies up to 8 px
of push over the first four ticks, independent of the local anchor. Defeat uses
the same collapse, then darkens the settled bead; play once and hold, never loop.
Respawn resets directly to idle in the host-selected facing at the spawn anchor.

## Critique and motion evidence

All ten tags were checked with `motion` at 1×. Patrol crossings were also
inspected at 4×, as was left recoil. Revised the first render's leg attachment
points so the supporting tripods alternate between front and rear roots;
the free toes travel above row 55. Defeat's settled bead was darkened to
distinguish its final hold from temporary hurt.

In `patrol_left` poses 1–4, planted world toe positions stay x26,31,36 with
−1 px host travel per pose. Poses 5–8 transfer support to x22,27,32.
At 4→5 the other tripod lands while the first lifts; at 8→1 the same pattern
continues another four pixels left. The right clip holds x27,32,37 then
x31,36,41 with +1 px travel. Both loops stay grounded. Pixel-hold animation
necessarily quantizes the motion at 1×; the supplied host speed and doubled
pursuit playback preserve those contact samples.

`hurt_left` pose 1 shows closed dark eye slits, a flattened attached bead and
the claw braced on row 55. Pose 3 is identical to idle. `defeat` poses 2–3
hold identical settled drawings, with no disappear/reappear loop. The open
claw and one-column eye separation remain visible in idle and all patrol poses.

## Verification — rounds 1–2 (superseded by round 3 below)

Used the exact factory runner supplied with this card. Commands after `<art>`:

```text
study docs/art/studies/glasswater-ordinary-Dewclaw/dewclaw.lua
motion docs/art/studies/glasswater-ordinary-Dewclaw/dewclaw.lua <tag> --floor 56 --scale 1 --out .tmp/<tag>.png
motion docs/art/studies/glasswater-ordinary-Dewclaw/dewclaw.lua patrol_left --floor 56 --travel -1 --scale 4 --out .tmp/patrol-large.png
motion docs/art/studies/glasswater-ordinary-Dewclaw/dewclaw.lua patrol_right --floor 56 --scale 4 --out .tmp/patrol_right-large.png
motion docs/art/studies/glasswater-ordinary-Dewclaw/dewclaw.lua hurt_left --floor 56 --scale 4 --out .tmp/hurt_left-large.png
lint
```

The `<tag>` command ran for all ten tags, with `--travel -1` for left patrol
and `--travel 1` for right patrol. Revised clips were rendered and reviewed again.
All floor checks pass. Two consecutive final study renders were byte-identical;
SHA-256 `63f600fe19bdd47a2dcb77767e47a02bd680aa33a288a45cbcea685ce8dac5f2`.
PNG inspection verified every frame's bounds listed above. Lint passed:
4 assets, 25 studies. Offline gallery playback is left to the factory gate;
all ten sequences have their own tags and durations for that review.

## Round 2 — gallery timing correction

The capture failure came from fractional millisecond durations: the gallery
timeline requires positive integers. Replaced per-frame fractional conversion
with rounded cumulative boundaries. No geometry, palette, tags or tick counts
changed; this continues the retained round-1 drawing rather than redrawing it.

Reran `study` twice, all ten `motion` tags at 1×, both patrol tags and left hurt
at 4×, and `lint` (4 assets, 25 studies passed). Both renders match the previous
PNG byte for byte with the SHA-256 above. Reviewed patrol 4→5 support transfer
and 8→1 seam, hurt pose 1's closed eyes and flattened bead, and idle pose 1's
eye gap and open claw. The attached target's three cues survive unchanged;
the compact bead and pincer simplifications and reed/flower contrast risks
remain as described above. Factory offline playback is still the final gate.
Direct validation with the gallery's shared `timeline` function passed all
32 positive integer durations and ten tag ranges. PNG bounds inspection also
confirmed every frame stays within x22–41, y40–55 with lowest opaque row 55.

## Round 3 — planted recoil correction

Addressed the review finding in `hurt_left`/`hurt_right` poses 1–2 and all
matching `defeat_left`/`defeat_right` poses. The compressed belly now ends on
row 53 instead of covering the feet on row 55. Three dark leg segments remain
visible on row 54, with bent toes on row 55 and transparent gaps between them.
The front support meets the braced claw; the middle and rear supports remain
separate beneath the body. Left leg stems are x27,32,37; right stems x26,31,36.
The anchor, all silhouette dimensions in the table, and every timing/tag remain
unchanged. This is a local revision of the retained drawing.

Checked all ten tags at 1× using the `motion` commands above, then both hurt
tags at 4×. In hurt pose 1 (frames 11 and 27), the belly is visibly above the
dark planted supports; pose 2 retains that stance, and pose 3 restores idle.
Defeat poses 2–3 keep those supports through the darkened final hold. Compared
with the attached target at gameplay scale, the lowered body now preserves its
crouched animal stance. Closed eyes and flattened violet bead with one glint
survive; the warm rim is compressed into a narrow band. The simplified bead
and pincer remain as documented above relative to B3. Idle pose 1 still has its
one-column eye gap and open claw. Patrol 4→5 transfers support and 8→1 continues
the planted loop; host travel and pursuit reuse remain as specified above.
The 48 px traveller and golden body were inspected at native scale. Bright reed
and violet flower contrast risks remain unchanged. No effects or overlays.

Reran `study` twice after the correction and compared the full PNG bytes: equal.
Current SHA-256:
`d38c2041549c1eb5f9de4f1cfd65bcbf9082ec0ba60faf637800fb877419e6fe`.
PNG checks passed all 32 frame bounds (19×15 idle, 19×16 patrol, 19×11 recoil),
the 2048×64 strip dimensions, and opaque dark leg pixels on rows 54–55 with
transparent gaps in all ten recoil/defeat frames. All motion floor checks pass.
`lint` passed: 4 assets, 25 studies. The ten named sequences and integer Lua
durations are ready for factory offline gallery playback; that playback is not
claimed here.
