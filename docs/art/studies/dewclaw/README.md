# Dewclaw

Original organic freshwater contact monster, facing left. A curious raised eye,
uneven crusher claw and worn copper-brown crescent shell surround a heavy purple
aether bead. No special attack, scenery, player, text or separate effect.

`dewclaw.lua` returns 25 deterministic transparent 64×64 frames;
`dewclaw.png` is their 1600×64 strip. Anchor **(32,56)**, last sole row **55**.
Walking height is 23–26 px, roughly half the approved First Crossing traveller.
Only the existing master palette is used. Shared `arcane.curves` constructs the
shell contour; the library is unchanged.

## Playback and contact

| Tag | Strip frames | Pose durations (ms) | Playback | Host travel |
| --- | --- | --- | --- | --- |
| Idle | 1–8 | 150 each; 1200 total | Loop | None |
| Walk | 9–14 | 70 each; 420 total | Loop | −2 horizontal px per pose; −12 per cycle |
| Hurt | 15–19 | 50,80,90,100,160; 480 total | Once, return to Idle | None in this study |
| Defeat | 20–25 | 60,90,110,140,180,700; 1280 total | Once, hold final pose | None |

The host owns translation; the local anchor never travels. Walking speed is
28.57 px/s left. Three far legs support poses 1–3 and three near legs support
4–6. Planted toe centres advance +2 locally per pose, cancelling host travel.
Swing feet clear the floor by 4–6 px. Support changes at 3→4 and 6→1 with no
airborne body pose. Idle feet remain planted through the one-pixel breath.
The bead and attached mouth feeler sway after the body changes height.

Trigger Hurt at incoming player contact (pose 1); the eye closes, claw tucks
and shell recoils right over fixed feet. Pose 2 is the recoil extreme. Pose 5
is pixel-identical to Idle pose 1. No outgoing attack/contact effect is implied.
Defeat starts with the same wince, then folds the legs, lowers the shell and
rests the claw on y55. The bead slumps on pose 4 and dims on pose 5. Poses 5–6
are identical for the final hold. All motion is on the animal layer; overlay
timing is not applicable.

## Visual review

Compared actual First Crossing traveller and Lantern Moth PNG poses and the
golden body at 1×. Dewclaw shares the dark outline, compact colour clusters and
upper-left highlights. Warm earth-coloured shell, horizontal bulk and quick
grounded steps contrast with the moth's teal wings and hovering silhouette.
The traveller's purple accent reappears as liquid aether. Shell texture is
limited to a broken upper-left highlight and a chipped rear ridge; the underside
stays quiet. The second pass lifts the pincer on pose 2 and drops it on pose 5.
The mint reflection on the bead stays visible against dark railings.
Across the six Walk transitions, including the wrap, the first strip changed
158, 141, 45, 148, 159 and 75 alpha-mask pixels. The revised strip changes
286, 218, 248, 196, 168 and 164. The support contacts stay fixed.

Inspected all four motion sheets at 1× and Walk enlarged to 4×. In Walk pose 2,
the far front toe stays at world x21 (x23 locally after −2 host travel), while
the near front foot passes above the floor; the abdomen leaves readable gaps
between the legs. Far tripod world contact spans remain x20–22,31–33,42–44
through poses 1–3; near tripod spans remain x16–18,27–29,38–40 through 4–6.
Checked 6→1: near support lifts as the far tripod lands further left.
Idle 8→1 and Hurt 5→Idle 1 are pixel-identical. Every frame ends at y55.

Revision after inspection: replaced the abrupt loss of the Defeat bead with
a flattened purple pool, followed by a dark hold. Re-inspected Defeat pose 4
at 1×: the pool stays nestled inside the crescent as the shell lowers.
The small far pincer is intentionally partly hidden behind the large near claw;
the feet overlap briefly during transfer. Playback review is left to the factory's
offline gallery, which reads the four Lua tags and durations above.

## Verification

Runner used:

```
.venv/bin/python tools/art/art.py
```

Commands appended to that runner:

```
study docs/art/studies/dewclaw/dewclaw.lua
motion docs/art/studies/dewclaw/dewclaw.lua Idle --floor 56 --out .tmp/Idle.png
motion docs/art/studies/dewclaw/dewclaw.lua Walk --floor 56 --travel -2 --out .tmp/Walk.png
motion docs/art/studies/dewclaw/dewclaw.lua Hurt --floor 56 --out .tmp/Hurt.png
motion docs/art/studies/dewclaw/dewclaw.lua Defeat --floor 56 --out .tmp/Defeat-final.png
motion docs/art/studies/dewclaw/dewclaw.lua Walk --floor 56 --travel -2 --scale 4 --out .tmp/walk-large.png
lint
```

Lint passed: 4 assets, 22 studies. Pixel checks confirmed the transparent strip
dimensions, y55 final occupied row in every frame, matching Idle loop endpoints,
exact Hurt recovery and identical final Defeat hold. Scratch motion sheets are
review aids, not deliverables. No game integration or lock changes.
