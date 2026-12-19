# Traveller movement study

**Owner decision · 19 December 2026.** Use **D · Relaxed** for the
Traveller's run. The owner selected D after comparing it with E in
revision 3 at `68fbdf9`. The accepted keys are `RelaxedRun`, cells 61–72
(one-based) in [the motion strip](motion.png). Keep the original jump,
landing, combat and movement rules. The other versions remain comparisons.

Run `make motion` from this checkout, or start a local game build with
`ARCANE_MOTION=1`. The study opens on D in room 2. Tap **M** or the **right face
button** to cycle D → E → A → B → C while moving. The controller's bottom button or
Space jumps. V still cycles the grey box and collision views. The study label
shows the selected animation even when the box hides it.

| Version | Run cycle at 150 px/s | Takeoff and landing |
| --- | --- | --- |
| A · Original | 72 px, 480 ms | Original First Crossing poses and playback |
| B · Agile | 60 px, 400 ms | Immediate extension, four ticks of landing |
| C · Expressive | 72 px, 480 ms | Wider reach, deeper compression, six ticks of landing |
| D · Relaxed | 72 px, 480 ms | Original takeoff and landing |
| E · Compact | 72 px, 480 ms | Original takeoff and landing |

Press once from D to compare E. Both use the same upper body and run
timing. E keeps the four planted poses per step and brings the free
boot closer to the body, with less knee lift and heel kick.

D keeps the original run timing and foot placements. It lowers the hands, tucks the elbows
closer to the body and reduces head and cape movement. All other actions
use A's original poses.

B and C take the first step, turn and stop on the input tick.
They select a vertical or travelling jump at takeoff and follow vertical
velocity through the arc. Movement can interrupt settling. Each version
draws the same player at the same feet with the same camera. Idle, slow
walking and combat use the original atlas. Regular play starts in the grey box view.
The Traveller uses D in every room. Only room 2 in the study allows switching.

## Controller review

1. Run back and forth along the starting platform. Watch the planted boot
   against the floor and the head against the horizon.
2. Tap, reverse without pausing, then release. Does the body show the change
   as soon as the stick moves? Try the same steps in the box view.
3. Jump in place, then jump the first gap. Hold forward through the landing,
   reverse on contact and try jumping again immediately.

If the box also feels sluggish, record the device, display and input before
changing more poses.

## Art and playback

[Motion keys](motion.lua) use the [First Crossing](../first-crossing-motion/)
profile, palette, boot construction and anchor at (32,56). B and C each have
30 cells, followed by 12 running poses each for D and E. The Lua durations
are for inspecting the drawings. The
[game](../../../../internal/travellerview/motion.go) controls playback by
travel, velocity and ticks. Regenerate from a worktree with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/traveller-motion/motion.lua
go test ./internal/travellerview
```
