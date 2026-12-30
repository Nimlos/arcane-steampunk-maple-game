# First Crossing · Traveller colour study

The [sprite source](traveller.lua) draws the unarmed beginner facing right.
The [transparent strip](traveller.png) has 237 cells of 64 × 64 px. Align
(32, 56) to the ground and keep one source pixel per game pixel. In the first
idle pose the crown starts at row 8 and the soles end at row 55.

Copper catches the light on the chestnut hair and the turned boot cuffs.
A light pixel ahead of the eye keeps it distinct from the outline. The pale
collar leads into a periwinkle ridge on the violet mantle. Follow the gold
binding to see the two corners curl after the shoulders reverse direction.

## Playback

Cell numbers start at one. Use the durations from the Lua tags for the study.
The host supplies horizontal travel and the jump arc.

| Tag | Cells | Duration | Join |
| --- | --- | ---: | --- |
| Idle | 1–24 | 2400 ms | Loop |
| Run | 25–96 | 480 ms | Loop over 72 px |
| Walk | 97–132 | 600 ms | Loop over 36 px |
| Leap | 133–172 | 667 ms | Continue to BrakeLeap |
| BrakeLeap | 173–187 | 250 ms | Settle into Idle |
| BasicAttack | 188–198 | 450 ms | Contact on pose 5, return to Idle |
| HeavyStrike | 199–213 | 733 ms | Contact on pose 7, return to Idle |
| PalmWave | 214–228 | 700 ms | Release on pose 8, return to Idle |
| Hurt | 229–237 | 433 ms | Return to Idle |

Idle and combat durations come from [First Crossing](../first-crossing-motion/traveller.lua).
The run follows [Spring G](../traveller-motion/spring.lua). The walk,
travelling leap and stop follow [Smooth F](../traveller-motion/smooth.lua).
The four stationary actions use the joint positions from column 0 of the
[combat atlas](../../motion/play/combat.lua). The study ends each action
before the extra idle pose. Gameplay adjusts the windup to the resolved hit.

## Review

The occupied pixels on row 55 match the source across all 237 poses.
No frame draws below the floor. All nine clips were reviewed at 1× and
key poses at 4×. The near hand briefly covers the vial as it crosses the
belt. The ponytail overlaps the mantle as the cloth lifts during descent.
Moving attacks, turns and combat effects live outside this study.

From a worktree under `.worktrees/`, rebuild and inspect the stride with

```sh
study=docs/art/studies/traveller-refinish/traveller.lua
../../.venv/bin/python ../../tools/art/art.py --root . study "$study"
../../.venv/bin/python ../../tools/art/art.py --root . motion "$study" Run \
  --floor 56 --travel 1 --out /tmp/traveller-refinish-run.png
```
