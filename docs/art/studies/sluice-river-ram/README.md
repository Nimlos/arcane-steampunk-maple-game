# Hollow Sluice river ram

This draft pairs the [Pixelaite source](ram.lua) with a [transparent strip](ram.png).
The [owner's direction](../../../production/caelbridge-creatures/README.md#hollow-sluice)
is a naturally dangerous, healthy animal. Keep the horns and fleece free of
corruption marks. The ram carries its weight low over dark hooves. A pale muzzle leads the
bronze curl, leaving a dark brow around the gold eye. The ivory ruff
separates the jaw from the forelegs. The slate coat has a few ochre marks
on its flank. At 1× the horn and chest carry the silhouette against water.

## Frame guide

The strip measures 2048 × 64 px. Each 64 × 64 cell places the foot anchor at
(32, 56). The following one-based ranges use the
[tough Dewclaw](../glasswater-tough-Dewclaw/) layout. Append `_left` or
`_right` to each tag. The simulation runs at 60 ticks per second.

| Tag | Left | Right | Ticks per pose | Exported milliseconds |
| --- | --- | --- | --- | --- |
| `idle` | 1 | 17 | 24 | 400 |
| `patrol` | 2–9 | 18–25 | 2 each | 33, 34, 33, 33, 34, 33, 33, 34 |
| `turn` | 10 | 26 | 45 | 750 |
| `hurt` | 11–13 | 27–29 | 2, 4, 2 | 33, 67, 33 |
| `defeat` | 14–16 | 30–32 | 4, 8, 30 | 67, 133, 500 |

- **Patrol and pursuit.** The hooves land in staggered diagonal pairs.
  The shoulders dip first, then the horn follows a pose later. Each stride
  covers 12 px. At 45 px/s, advance one pose every 1.5 px or two ticks.
  At 75 px/s use the same distance and carry the fractional phase forward.
  This plays the same eight poses at 5/3 speed.
- **Turn.** Show the new facing immediately. The ram spreads its hooves
  and lowers the crown 5 px for the stationary pause. Resume patrol at
  pose 1. The dip signals a change of direction without a lunge.
- **Hurt.** The eyes close and both forefeet lift while the hind feet brace.
  The head rocks farther back on pose 2. Pose 3 restores idle. The host
  supplies any displacement.
- **Defeat.** Begin with the initial flinch. Fold the knees and settle the
  muzzle over the forelegs. Hold the final pose until respawn.

## Review

Inspected all ten tags with `art.py motion --floor 56` at 1× and 4×.
Every pose touches row 55 and fits inside x12–51, y24–55 inclusive.
The idle crown reaches row 24, the turn reaches row 29 and the settled
defeat reaches row 34. Both facings share mirrored silhouettes with
separate upper-left highlights.

During left patrol, the near front hoof starts at x26, 28, 29 and 31 on
poses 1–4. With travel of −1.5 px per pose its leading edge alternates
between x26 and x26.5. The far front hoof takes over on poses 5–8.
The motion tool accepts whole-pixel travel, so these half-pixel offsets
were checked against the exported contact rows. Pursuit and the final
defeat hold depend on host playback.
