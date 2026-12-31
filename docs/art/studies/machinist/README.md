# Reedbank Machinist

A costume and Snap Shut study for the [standalone trial](../../../../spikes/snap-shut).
The [First Crossing Traveller](../first-crossing-motion) supplies the eight-pixel
profile, joint keys, gait clock and boot cut. The [V2 sheet](../../targets/machinist-kit-v2.png)
and recovered Codex studies supply the short vermilion Winch jacket,
folded sleeves, high indigo waist and open glove. The production Traveller
and gear anchors stay unchanged.

## Strip layout

Each right-facing cel is 64 × 64 with the foot anchor at (32,56) and the last
ground pixel on row 55. The game supplies horizontal travel and jump height.
Indices below are one-based.

| Cels | Layer | Timing |
| --- | --- | --- |
| 1–24 | Idle | 100 ms per pose |
| 25–36, 37–48 | Walk and Run | 36 px and 72 px per cycle |
| 49–67 | Takeoff through landing | First Crossing air and landing keys |
| 68–79, 85–94 | Basic strike and hurt | 500 ms each, with 80–84 reserved for the original impact slots |
| 95–103 | Snap upper body | Release 1–5, recoil 6–7, return and catch 8–9 |
| 104 | Guard upper body | While the plate is up and on the block tick |
| 105–198 | Legs alone | Same index as the full figure plus 104 |

The [renderer](../../../../internal/machinist/operator.go) keeps the legs moving in
the direction of travel. It aligns the upper body to the hip and turns the
glove toward the target. A single #fff8ff glint marks the palm on each
visible full or upper body. In Ready the glint is at (44,24). Its mirrored
position is (19,24). The claw floats 14 px ahead and 14–16 px above it.

## Floating tools

The [wheel](../machinist-wheel.lua) uses eight hover frames behind the
shoulder and eight larger spin frames when deployed. The pointed
[grenade](../machinist-plumb.lua) comes from the Codex Floating plates
study. It moves out behind the trailing boot during a stride. The tools
bob independently while practice waits for input. Pause freezes them.

The [claw](../machinist-jaw.lua) has five 64 × 40 cells anchored at (32,20).
The idle and flight drawings give way to separate upper and lower jaws
and a violet spindle. The jaws open around the live 48 × 16 target area.
Draw them behind the shells so both reactions remain visible.

A close tap uses gestures 1 and 3 and closes on update 3. A throw uses
gestures 1–5, clears the palm over six updates and closes on update 12.
The last four gestures take 3, 4, 5 and 7 updates. The jaws stay closed
for five updates including contact, then arc back to the moving palm.
Guard folds the claw into a curved plate. Interrupting clears the throw.

Center one [burst](../machinist-impact.lua) on each confirmed contact,
two updates per frame for 12 updates. Empty bites return without sparks.

## Six-skill assembly

The [current renderer](../../../../internal/machinist/currents.go) reuses the
original Codex [exchange](../machinist-exchange.lua) and
[implosion](../machinist-implosion.lua) strips from Motion II. Each study
has 20 cells of 192 × 96. Ground is row 86. The live trial selects the
following one-based poses using events from the simulation.

| Moment | Drawing and placement |
| --- | --- |
| Swap | Map x38 to the wheel and x143 to the new player position. Play 10–13 across 12 updates. |
| Wheel struck | Mirror the wave in 14–19 across the wheel. Keep a single star above both waves. |
| Grenade | The [pod](../machinist-pod.lua) opens on landing. Center 12–14 at x125 as the shells slide together, then 15–19 for one flash and the falling drops. |
| Grand Assembly | The [crab](../machinist-crab.lua) stands at (104,88). The 36-update sequence opens from the shoulder before the spread on pose 3 and the snap on pose 5 or 14. Dim it behind the wearer while their silhouettes overlap. |
| Copper Dividend | One [tooth](../machinist-tooth.lua) per refund, six frames at three updates each. |
| Bubble Glass | Loop [glass](../machinist-bubble.lua) poses 1–4 at six updates each. On absorption play 5–8 on the impact side at three updates each. |

### Grand Assembly · shoulder launch

The [renderer](../../../../internal/machinist/assembly.go) starts poses 9–13
behind the jacket. The small brass clasp follows the wearer during a hold.
An interrupted hold cancels the gesture. Once committed, the violet heart
lifts from the last shoulder position to the pivot of pose 1 at (104,37).
The next eight drawings use the original (104,88) floor anchor. The first
12 updates of the 36 show the shell unfolding. The other 24 carry the
spread, strike and fold. On update 12 both outer feet plant on strip
row 86. The knees compress on update 14, then rise into the spread.
On update 25 an empty close holds pose 5. A catch uses pose 14 for
two updates and 15 for three, then rejoins the fold on pose 6. The
opaque arcs and chips sit behind the player and targets. The separate
hit flashes draw in front. Check both the boot and wheel versions
with the targets in motion.

## Review

Render the Lua with the art runner's study command. Check Idle, Walk,
Run, Air, BasicAttack and Hurt with motion and floor 56. Inspect Snap and
Guard as upper bodies, then check their alignment in the trial. Press E
for the left-facing double catch, 1 then L for a close tap, or 2 then L
and G in quick succession to recall into guard. In 2, jump and tap L
during ascent to check the glove and grenade against the moving legs.
