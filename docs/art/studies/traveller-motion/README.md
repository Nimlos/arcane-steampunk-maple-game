# Traveller movement study

**Owner decision · 21 December 2026.** Use **G · Spring** for the illustrated
Traveller's run in every room. The owner approved revision 1 at `d542c56`
after comparing it with F at game speed. Tap **M** once in the movement
study to see F at the same point in the stride. G keeps the Traveller's
profile, costume, foot anchor, speed and simulation.

**Previous decision · 21 December 2026.** The owner approved **F · Smooth**
revision 2 at `f20da28`.
F fills in the drawings between the twelve Relaxed keys.
D plays the previous live set, including the
[20 December transitions and combat](../../motion/). Both follow the same input,
movement rules, hit timing and camera.

**Previous decision · 19 December 2026.** The owner selected **D · Relaxed**
after comparing it with E in revision 3 at `68fbdf9`. The accepted keys are
`RelaxedRun`, cells 61–72 (one-based) in [the motion strip](motion.png).

Run `make motion` from this checkout, or start a local game build with
`ARCANE_MOTION=1`. The study opens on G in room 2. Tap **M** or the **right face
button** to cycle G → F → D → E → A → B → C → G while moving. The controller's bottom button or
Space jumps. V still cycles the grey box and collision views. The study label
shows the selected animation even when the box hides it.

| Version | Run cycle at 150 px/s | Takeoff and landing |
| --- | --- | --- |
| A · Original | 72 px, 480 ms | Original First Crossing poses and playback |
| B · Agile | 60 px, 400 ms | Immediate extension, four ticks of landing |
| C · Expressive | 72 px, 480 ms | Wider reach, deeper compression, six ticks of landing |
| D · Relaxed | 72 px, 480 ms | 20 December takeoff and landing |
| E · Compact | 72 px, 480 ms | Original takeoff and landing |
| F · Smooth | 72 px, 480 ms | Follow the arc each tick and settle into the next step |
| G · Spring | 72 px, 480 ms | F jump, new run out of landing |

Press once from D to compare E. Both use the same upper body and run
timing. E keeps the four planted poses per step and brings the free
boot closer to the body, with less knee lift and heel kick.

D keeps the original run timing and foot placements. It lowers the hands, tucks the elbows
closer to the body and reduces head and cape movement.

B and C take the first step, turn and stop on the input tick.
They select a vertical or travelling jump at takeoff and follow vertical
velocity through the arc. Movement can interrupt settling. Each version
draws the same player at the same feet with the same camera. A, B, C and E
use the original atlas for idle, slow walking and combat.

Run `make pump` for the grey box view or `ARCANE_TRAVELLER=1 make pump`
for the illustrated Traveller at the pumping station. Only room 2 in the
movement study allows switching animations.

## Controller review

1. Run back and forth along the starting platform. Watch the planted boot
   against the floor and the head against the horizon.
2. Tap, reverse without pausing, then release. Does the body show the change
   as soon as the stick moves? Try the same steps in the box view.
3. Jump in place, then jump the first gap. Hold forward through the landing,
   reverse on contact and try jumping again immediately.
4. Attack while running, then move back during a swing. Check the footfall
   against the ground and the attacking hand against the effect.

If the box also feels sluggish, record the device, display and input before
changing more poses.

## G · Spring

[The new run](spring.lua) has its own leg, arm and torso keys. Each
36 px step starts with ten pixels of flat support. The heel then rolls up
over ten pixels while the toe stays planted. Both boots clear the ground
for the last 16 px. At 150 px/s each step takes 240 ms. After adding host
travel, the planted toe stays at x44 relative to the first contact frame.
The second toe lands 36 px ahead. The ground starts at y56.

The hips drop into the step before the shoulders. The forearm folds as
the opposite knee drives forward. Follow the gold seam from the shoulder
to the split hem to see the cloth lag behind the torso. The ponytail and
satchel have separate delays.

The [strip](spring.png) has 324 samples. Run covers a full stride. Launch
and Recover each cover the first 18 px from idle or landing. Turn1–3 each
cover a stride so a reversal can begin anywhere. They play for two ticks
each while the feet keep moving. Forward strikes use the same running legs
between the shared combat layers. Walk, jumping, stops, turns on landing
and attacks while retreating retain F's drawings.

## Art and playback

[Motion keys](motion.lua) use the [First Crossing](../first-crossing-motion/)
profile, palette, boot construction and anchor at (32,56). B and C each have
30 cells, followed by 12 running poses each for D and E.

[Smooth](smooth.lua) draws the joints between keys before rasterizing each
64 × 64 pose. The planted foot moves back by the exact number of pixels the
anchor travels forward, with the same rounding in both directions. Each
sixth run sample matches the corresponding D key pixel for pixel. Lua
durations are for inspecting the drawings. [Playback](../../../../internal/travellerview/smooth.go)
selects one sample per update at 60 Hz. Each new input can interrupt a transition.

| Tag | Samples | Playback |
| --- | ---: | --- |
| Run, Walk | 72, 36 | One drawing per pixel travelled, looping |
| Drive, Recover | 18 each | First 18 px from idle or landing, then join Run |
| Turn1, Turn2, Turn3 | 72 each | Reflect the supporting step, then change cape shape every two ticks for six ticks |
| Jump, Leap | 40 each | 19 rising and 21 falling samples, switch at the actual apex and hold the final pose on a long descent |
| Land, BrakeLeap | 15 each | Settle on contact until movement or a jump takes over |
| Catch, Block, Tap | 11, 11, 8 | Release from flight, support or a short push |

Keep the existing idle, pace changes, ledge drops, ceiling hits, midair
steering, late hand change, landing turns and immediate second jump poses.
Stationary strikes, retreat and airborne attacks keep the existing combat
drawings. Forward moving attacks draw the far arm and mantle, then the
moving legs, then the torso, head, gear, near arm and collar. These three
layers share one texture. The effects and hit flashes draw over the body at
their original times and offsets. All use nearest-neighbour sampling and
source-over compositing.

Regenerate G, F and the moving combat layers from a worktree with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/traveller-motion/spring.lua
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/traveller-motion/smooth.lua
../../.venv/bin/python docs/art/motion/render.py
sha256sum --quiet -c docs/art/motion/approved.sha256
go test ./internal/travellerview
```

Use `render.py --check` to compare the motion sheets without rewriting them.
For A–E, the study source is `motion.lua`. Check the run against the floor with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" motion docs/art/studies/traveller-motion/spring.lua Run --floor 56 --travel 1 --out /tmp/traveller-run.png
```
