# Tough Dewclaw — #162

Original deterministic Lua geometry for the single Glasswater pipe creature.
Deliverables: [dewclaw.lua](dewclaw.lua), [dewclaw.png](dewclaw.png), this README.
Shared palette, no imported image pixels, backgrounds, guides, effects or integration.

## Geometry and visual review

Round 3 addresses the remaining obscured-leg finding in both patrol tags.
The patrol shell's lower contour rises by up to 3 px, exposing the upper
segments; planted knees move from row52 to row50 and the near knee projects
3 px from its toe. This gives the angled shin five rows down to its planted
toe, instead of hiding most of the limb beneath the heavy underside.
Toe samples, lift heights, timing and every non-patrol frame are unchanged.
Checked patrol poses 4→5 and 8→1 in both facings at 1× and 4×: pose4 exposes
the near tripod's angled shins; pose5 exposes the opposite far-knee bend.
Pose8's far support transfers to pose1's near support without a below-floor
pixel. The three planted feet remain separated on row55. The front support
stays behind the claw and the jaw gap remains open in patrol pose4.

Idle pose1 and every patrol pose now have a descending return lip at the violet
tip (left x34–36), an open throat, and a stepped concave inner contour down to
the rounded base. The corresponding right-facing shape has separately placed
upper-left highlights. Compared directly with the approved sheet at gameplay
scale, the paired eyes, warm crescent and hooked curl remain distinct; shell
mottling remains simplified into broad facets. Compared with round1, the visible
knees and deeper hook restored the gestures reviewed in round2. This round
opens space beneath the patrol shell so those knees can read at gameplay scale.
Compared with the approved target, articulated legs now carry the stance;
the shell is slightly shallower during patrol to expose them within the fixed
40×31 silhouette. Hurt poses
1–2 retain the low compressed silhouette and pose3 restores idle exactly.

The transparent 2048×64 strip contains 32 native 64×64 frames. Anchor (32,56),
sole row 55, unchanged contact rectangle x12–51, y24–55 inclusive.
Measured alpha bounds in both facings:

| Pose | Inclusive bounds | Size |
| --- | --- | --- |
| Idle, turn, hurt recovery | x12–51, y26–55 | 40×30 |
| Every patrol pose | x12–51, y25–55 | 40×31 |
| Recoil, defeat | x12–51, y30–55 | 40×26 |

Compared the supplied approved tough sheet with the actual PNG and all ten
motion sheets at 1×, alongside the actual B3 concept, First Crossing's 48 px
traveller and golden body PNGs. The paired bright stalk eyes, warm crescent
and tall hooked violet curl survive. Idle left frame 1 keeps a transparent
jaw gap around x12–20, y47–48. The front support sits behind the claw,
with its toes exposed below the joint; the jaw is never filled by a leg.
The pincer extremity is x12, six pixels inward from B3's x6. The rear remains
x51. This is a new drawing, not a rescaled B3 strip.

Compared with B3, the silhouette is narrower, the claw is tucked, and recoil
compresses to 26 pixels tall. The target's fine mottling and serrations become
two shell facets and broad claw fingers. The curl retains its open return and
rounded base but simplifies the target's internal swirls. After initial review,
added shell facets and a curved lower violet reflection to improve volume.
Upper-left eye, claw, shell and curl highlights are drawn separately per facing;
the right-facing glint remains on screen upper-left. Outline weight and palette
match the golden body. The organic animal needs no machinery.

Violet current can obscure the curl's interior and dark outline. Its pale tip,
warm surrounding crescent and clear foreground placement should carry recognition;
integration should review contrast on the actual pipe backdrop. No scenery is
included here. The creature remains substantially lower than the 48 px traveller.

## Playback contract for #144

Frame ranges are one-based; each sequence has its own Lua tag and positive integer
millisecond durations for factory gallery playback. Host simulation uses exact ticks.

| Tags | Left frames | Right frames | Tick durations | Exported milliseconds |
| --- | --- | --- | --- | --- |
| `idle_left`, `idle_right` | 1 | 17 | 24 | 400 |
| `patrol_left`, `patrol_right` | 2–9 | 18–25 | 2 each | 33,34,33,33,34,33,33,34 |
| `turn_left`, `turn_right` | 10 | 26 | 45 | 750 |
| `hurt_left`, `hurt_right` | 11–13 | 27–29 | 2,4,2 | 33,67,33 |
| `defeat_left`, `defeat_right` | 14–16 | 30–32 | 4,8,30 | 67,133,500 |

Idle holds planted. Patrol loops over 16 ticks, with host travel ±0.75 px/tick,
±1.5 px per pose and ±12 px per loop. Pursuit reuses patrol at 5/3 playback speed:
1.2 ticks per pose, 9.6 ticks per loop, host travel ±1.25 px/tick. Advance a
fractional animation clock to preserve stride distance; do not round every pose
to a fixed integer tick count. Export millisecond rounding does not change host tuning.

Reverse facing at the start of the stationary 45-tick turn pause, selecting the
destination-facing turn tag immediately. Then enter destination patrol pose 1.
Contact reuses the active locomotion/idle pose; there is no new attack or hit overlay.
Hurt enters compressed, closed-eye recoil immediately for ticks 0–5, restores exact
idle for ticks 6–7, then returns to the host-selected state. The host supplies up to
4 px push during ticks 0–3. No translation or knockback is baked into the sprite.
Defeat plays once and holds its final darkened curl pose. Respawn resets to idle
at the spawn anchor in the host-selected facing. There are no separate overlays.

## Motion evidence

Inspected all ten tags at 1×, left patrol and hurt enlarged, and right patrol
enlarged for leg crossings. In patrol poses 4→5 the first tripod lifts and the
second takes support. The 8→1 seam repeats that transfer with all supporting toes
on row55; swing toes clear the floor by 2–4 px. Left first-tripod toe centers for
poses 1–4 are x24,26,27,29 (other two +9 and +18). With exact host travel their
world samples are x24,24.5,24,24.5. Second-tripod front centers are x22,24,25,27
on poses 5–8, giving world samples x16,16.5,16,16.5. Next loop's first support
lands at world x12. Right-facing sampling is the reflected equivalent.
The half-pixel alternation is native raster quantization, not cumulative drift;
the host must use consistent position snapping. Pixel-held frames cannot represent
continuous subpixel foot motion between samples.

Hurt left pose 1 (frame11) visibly braces the claw on row55 while keeping separate
middle/rear feet and a low shell above them. The curl compresses four pixels;
closed eye slits distinguish recoil immediately. Right frame27 retains the same
stance. Hurt pose3 in each facing is byte-identical to its idle frame. Defeat
poses2–3 hold identical geometry and a darker violet fill. Idle pose1 and patrol
pose4 retain the open jaw, paired eyes, planted front support and attached curl.

## Verification

Used the supplied factory runner, represented below by `<art>`:

```text
<art> study docs/art/studies/glasswater-tough-Dewclaw/dewclaw.lua
<art> motion docs/art/studies/glasswater-tough-Dewclaw/dewclaw.lua <tag> --floor 56 --scale 1 --out .tmp/tough-<tag>.png
<art> motion docs/art/studies/glasswater-tough-Dewclaw/dewclaw.lua patrol_left --floor 56 --scale 4 --out .tmp/tough-patrol4.png
<art> motion docs/art/studies/glasswater-tough-Dewclaw/dewclaw.lua patrol_right --floor 56 --scale 4 --out .tmp/tough-right4.png
<art> motion docs/art/studies/glasswater-tough-Dewclaw/dewclaw.lua hurt_left --floor 56 --scale 4 --out .tmp/tough-hurt4.png
<art> lint
```

Round2 checked all ten tags. Round3 reran both changed patrol tags at 1× and 4×;
the other eight tags are byte-identical to round2. All patrol floor checks pass.
The motion tool rejects fractional `--travel`, so sheets use local anchor space;
the exact 1.5 px host displacement was checked arithmetically above.
Two final `study` renders compared byte-identical. PNG alpha bounds were measured
for all 32 frames; both hurt recoveries were compared byte-for-byte to idle.
Round3 also compared every frame's row55 pixels against round2: all unchanged.
SHA-256: `0fdd1ff5643ff1a790be6df46c49d77e75d17d650b98bb3bb07fe6f6836885af`.
`lint` passed: 4 assets, 28 studies. Offline gallery playback remains the factory
gate; this report claims motion-sheet review, not gallery playback.
