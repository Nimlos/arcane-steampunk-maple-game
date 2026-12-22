# A walk to the sluice · blockout proposal

Review the [scaled layout](layout.json) alongside the [concepts](brief.md)
and [encounters](gameplay.md). Try one continuous low path with two optional
high loops. A first visit should reveal the next destination before each
commitment. On a return trip a player can go straight to the patrol they
want. The geometry awaits owner approval.

## Read the map

All coordinates are world pixels from the top left. The floor is solid
from x0 to the map width, starting at `floor` and extending down. Build on a
16 px grid. Keep the camera at y0 and clamp x to the player's centre minus
320 between 0 and width minus 640. Inspect every `cameraStops` value and
the pans between them. The world occupies rows 0–305 of the 640 × 360 view
for the 54 px HUD trial. Give the terminal's 954 px painting 6 px of extra
quay at the right. Keep the artist's anchors at the left.

- `spawn` gives the player's horizontal centre and bottom of feet on first
  entry and local fall recovery. Use the Plaza recovery marker for defeat.
- `exits` gives x on this floor, `to` map ID, `at` arrival x on that map's
  floor and `via` cue. Require a fresh Up press while grounded on the floor,
  with the centre within 16 px of x. The arrival is 48 px clear of the
  equivalent cue's centre. For the cabin, `from` selects the single active
  direction after docking. Never show two dots there.
- `shelves` are one-way tops [left, right, y] excluding the right edge.
  `landmarks` are reference points. Props, stairs, ropes, ladder and lift
  have no collision or interaction in this pass.
- Each entry in `patrols` starts with centre x, feet at floor. Its `min` and `max`
  are inclusive centre limits. Expand once by half the body width for the
  full-height area rectangle. The two dormice share that area. Keep marker
  order left to right. Ordinary bodies are 20 × 16, tough 40 × 32.
- `safe` intervals are proposed staging clearances for a stationary player's
  centre outside patrol reach. They confer no immunity. Pursuit stays
  inside the same area and stops when the player's feet leave it. A moving
  player or a shove can carry them out of a clearance.

## Both ways

Each pair below gives **exit x → destination spawn x**. Read the outward
column down and return column up. All feet use the corresponding floor.

| Link | Outward | Return | Approach cue |
| --- | --- | --- | --- |
| Station ↔ Plaza | 576 → 96 | 48 → 528 | Bright arch past conductor, market arcade on return |
| Plaza ↔ Terminal | 592 → 96 | 48 → 544 | Koi pennant beyond lift, canopy arch near clock |
| Terminal ↔ Cabin | 576 → 96 | 48 → 528 | Open boarding plate, left door on arrival |
| Cabin ↔ Landing | 48 → 176 | 128 → 96 | Left door on arrival, gangplank on return |
| Landing ↔ Reedbank | 592 → 96 | 48 → 544 | Reed path and pier posts |
| Reedbank ↔ Orchard | 2512 → 96 | 48 → 2464 | Willow arch and orchard wall |
| Orchard ↔ Sluice | 1232 → 96 | 48 → 1184 | Path past the small root door and broken aqueduct |

Start by the train at x144. Keep the space by the fountain at x320 clear
for groups. Reserve Plaza x448 for a future Commission contact. The
pennant marks the direct test route to the quay. At boarding x576 the
camera begins at 256, placing the attendant at screen x416. Keep the
bottom 18 visible pixels below the quay lip clear. Test the trip in each
direction with the [boarding clock](gameplay.md#boarding-in-either-direction).
Players can wait indefinitely aboard after docking or regroup on the pier.

## Hunting routes

**Reedbank.** Three independent patrol areas span [240,400), [464,624)
and [1664,1888). Enter on a broad bank with the first two in sight. The
x416–448 gap has just 4 px of body clearance at its extremes. Use the
centre x432 for a brief pause and go back to x208 for a longer recovery.
Past x656, take the grotto floor and footbridge at x1312–1472, or jump
across the floating banks. Test discovery on the high ledge while grounded
at y128 with x in [1184,1248). Keep the vein hidden before discovery and
the moth decorative. Rejoin before the third patrol. Walk to the willow
at x2480 and return to repeat the last hunt. The wide concept suggested
two screens of height. This first proof compresses the climb into one
view so the lower route stays visible throughout. On the right edge at x1616,
walk off until the centre passes x1628 and release movement. Land near
x1630, before the next patrol. A running jump off that edge can land
on a Dewclaw. Check that the player sees it before committing.

**Orchard.** Dormice share [352,768). From x96, walk in for the group
attack or start the picking route from x192. The outer shelves extend
beyond both ends of pursuit. Return to the floor on the outside of either
one. Dropping early into the patrol is a risk. No ladder input is required.
Keep the tree door decorative so the single marked path reads clearly.

**Sluice.** At x464 on the high watch ledge, x144–783 is visible including
the whole patrol [528,752). Step down carefully or remain below. The ledge
ends before the ram, so jumping off it toward the patrol is a commitment.
At the far arch x1200 look back, then approach from the right. This is the
turnaround. The arch has no exit cue. Test whether the lit arch wrongly
suggests another map before adding any more detail.

## Traversal checks

Use [tuning](../../../data/tuning.json), the
[step order](../../../internal/sim/sim.go) and the 24 × 48 player.
Horizontal motion precedes the jump. At full speed, after n steps travel
is 2.5n px and free rise is (1760n − 44n(n−1)) / 256 px. Maximum rise
is 72.1875 at steps 20–21. The highest top in both hunts is y128, leaving
7.8125 px above the body at peak. Check hair and overhead effects separately.

One-way support is **new work**. Ignore tops while rising and moving
sideways. On descent accept a crossing of the top from above with positive
horizontal overlap, snap feet to its y, and retain support while overlapping.
Standing at x288 on the Orchard floor must allow a vertical jump through
the shelf at y208 and a landing there on step 33. At x212 the player's
right edge only touches the shelf. The same jump returns to the floor.
Walk off either end to descend. No drop-through command is needed.

| Destination relative to takeoff | Step on descent | Full travel |
| --- | --- | --- |
| Up 48 | 33 | 82.5 px |
| Up 32 | 36 | 90 px |
| Same | 41 | 102.5 px |
| Down 32 | 46 | 115 px |
| Down 48 | 47 | 117.5 px |

For each neighbouring pair, take off 24 px inside the launch lip and
hold toward the 32 px gap. The landing centre is 26.5–61.5 px inside the
next lip. Even the shortest 96 px shelf supports both feet. Reverse the
same test. Enter either loop with a 48 px rise from the floor 32 px
outside the first shelf. All landings are within one camera view of
takeoff. These calculations validate spacing. Retest the new support
logic and the actual HUD once the route exists.

## Ram replay

Use the current [roam](../../../internal/sim/monster.go) and
[contact](../../../internal/sim/contact.go) rules. Keep the visible ram
within the 40 × 32 body. The 2 px player inset requires 30 px of rise
or 30 px of horizontal separation. At steps 5–36 the feet clear 30 px.
With the ram paused and a starting gap of 52 px, horizontal separation
is 42 px at step 4 and 40.5 px at step 37. The jump clears without
upgrading movement. A 70 px wide body in the painting would need 45 px
of separation and would clip.

Measured in a temporary Go test using `sim.New` and `World.Step` on a flat
fixture at `ac599c0`. These checks isolate the ram from the proposed
one-way ledges and transitions. Use the following inputs to reproduce.

1. Construct an 80 × 23 tile `level.Map` with 16 px tiles, solid from row
   16 down. Give the ram area x528 width 224 from y0 through row 22.
   Place a single tough marker at (640,256). Use `tuning.Default()`.
2. Run each row twice. Set d to +1 for outward or −1 for return. Spawn
   at the listed x on y256. Set monster direction to −d before stepping.
   Wait with empty commands for the listed steps. After 123 steps the ram
   has just turned at x548 or x732 with a 45-step pause.
3. For n from 1 to 128 call `w.Step(sim.Command{Move:d, Jump:n==1})`.
   Confirm feet on the floor at step 41 and the player past the patrol at
   step 128. No attack, skill or prior protection.

| Case | Spawn x outward / return | Wait | Landing x outward / return | HP |
| --- | --- | --- | --- | --- |
| Jump at turn | 496 / 784 | 123 | 598.5 / 681.5 | 100 |
| Jump too far back | 470 / 810 | 123 | 578.5 / 701.5 | 75 |
| Ram moving toward player | 572 / 708 | 0 | 674.5 / 605.5 | 100 |

The first case reaches x816 / 464 after 128 steps. The early jump takes
one hit at step 37 and lands with 56 protection ticks. In play, watch for
the turn and jump promptly. Check whether a first-time player reads it
from both sides, sees the landing and can steer away after a clip.
