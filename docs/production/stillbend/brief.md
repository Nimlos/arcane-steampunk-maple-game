# Stillbend · The spring above the entrance

[First visit](../../../spikes/03-layout/walk.html#stillbend-blind) · [Walk this layout](../../../spikes/03-layout/walk.html#stillbend) · [Controls and checks](../../../spikes/03-layout/README.md)

**Layout proposal 1 · 30 December 2026 · N02 · Hunter levels 0–3**

A traveller follows bubbles beyond Hollow Sluice and sees the spring
almost directly overhead. Its bank forms a roof. Walk under it to find
the way up. Coming back along the roof, jump a break to reach the spring
or walk off between the two patrols for another hunt.

**Try the broken roof.** A continuous roof makes the trip home easier.
The break lets the player choose when to rejoin the hunt. A missed jump
has the same result as deliberately dropping back in. Watch whether
someone who wanted the spring enjoys the second lap.

This is the [sheltered backwater proposal](../world-map/levels.md#what-changes-in-play)
on the wild side of the [approved inlet](../world-map/caelbridge-sites.md).
It overlaps [Reedbank and Orchard](../reed-delta/README.md#what-is-already-playable).
The crossing is the risk. An explorer can stay here with a basic attack
or leave immediately. The name, connection, environment, hunter range
and discovery remain open. The playable lookout, ram and level cap stay
as they are. No commission or roster approval.

## Walk the bend

- **From the west.** Stop at the mouth, where the spring, return exit
  and first patrol all fit in view. Slip past each ordinary patrol or
  fight it. Use the middle stretch to rest. Keep going after clearing the
  second body until past x998. It can turn back under a stationary player.
- **From the east wall.** Jump straight up against the wall, then climb
  left in two jumps. The low step extends to the wall so someone still
  pressing right can land there. Alternatively, retrace the floor and
  approach each patrol from its other side.
- **At the break.** From x696 both inner patrol ends are visible. Walking
  off puts the full west patrol in view on landing. Jumping across instead
  leads to the spring at (304,144). Its position explains the bubbles
  below. Walk west off the last lip to land beside the way home.
  A future Journal entry could recognise finding the spring once.
  No interaction, quest, kill or upgrade unlocks the route.

## Blockout

World pixels, origin at top left. Width 1408. Inspect the 640 × 306
world at camera x0, 320, 376 and 768 and while panning between them.
Rectangles exclude the right and bottom edges. One-way tops exclude the
right edge. The solid roof leaves 128 px below it, enough for a full
jump with nearly 8 px above the body. The study uses solid tiles on two
levels, beyond the flat floor and one-way shelves in the expedition files.

| Feature | Coordinates |
| --- | --- |
| West mouth | Arrive (112,288). Tap Up at (64,288) to return towards the sluice. Only proposed external link. |
| Solid floor | (0,288) to (1408,368) |
| Solid roof | (224,144) to (592,160) and (704,144) to (1088,160) |
| One-way lips at the break | x592–624 and x672–704 at y144. The short lips leave room for the falling body to clear the opposite wall. |
| One-way steps at the bend | x1264–1408 at y240 and x1120–1232 at y192 |
| Ordinary test bodies | Floor y288. West starts x424 moving right within x352–496. East starts x904 moving left within x832–976. |
| Clear floor centres | x12–330, x518–810 and x998–1396, accounting for both bodies. Allow more room for shove. |

The two test boxes use [ordinary tuning](../../../data/tuning.json).
Enemy levels, specific forms and final population await
[separate roster review](../monster-library/README.md#select-a-hunting-ground-roster).

## Checks for review

In a fresh simulation at `7768ca8`, hold right for 514 ticks and tap jump
on ticks 134 and 297. Immediately hold left for 533 ticks. Count from
one again on the return. All three scripts finish at (63.5,288) with
100 HP in 17.45 seconds, before using Up. No attacks or pauses.

| Leftward trip | Jump ticks | Observation |
| --- | --- | --- |
| Spring | 1, 45, 101, 281 | x303.5 on the roof at tick 437. Drop by the mouth at x138.5. |
| Rejoin the hunt | 1, 45, 101, 356 | Land at x586 on tick 324. Another 27 ticks left still keep the whole body clear of the west patrol. |
| Stay low | 196, 356 | Two jumps past living patrols. No climb or spring visit. |

Moving only the spring jump to tick 263 or 295 drops the traveller at
x601 or x586. Walking off the second step from x1144 lands at x1065.
Both the break and that step allowed at least 18 further ticks left
without contact across a full 636-tick patrol cycle and starting offsets
of −5 to +5 whole pixels. See the [drop tests](../../../spikes/03-layout/hunt_test.go).

**What the miss costs.** Try the fourth replay. Jump one tick late at
295. Land between patrols on tick 838 of the full trip, turn right for
324 ticks and jump on the 110th to pass the eastern patrol. At the wall,
repeat the spring route. The next attempt is on tick 1443, **10.08
seconds after landing**. The round trip takes 28.25 seconds with no
hits. If someone who misses simply leaves, compare the same route
with the gap closed before spending more time on the climb.

**A quiet place to stay.** A five-minute scripted hunter at x527.5
facing west defeated 38 with basic attacks. Alternating between x527.5
and x800 after each defeat gave 33. Both avoided contact. Each attacked
only while stopped, outside a swing and within 50 px of a live target.
A calm position can reward a weary traveller. Test whether anyone still
chooses to move between fights. These counts describe one timing strategy.

**Blind prompt.** “Reach the spring and come back to the entrance.”
Observe the first turn and any recovery. On the second visit ask where
they would stop to hunt. Human play and controller comfort are open.

## Audio

Proposal for a future listening test. Leave music quiet through the
whole bend. Let the sluice recede into soft bubbling on entry and
reverse that transition on departure. Keep the spring audible on repeat
visits without a recurring discovery sting. Reuse
[firm ground and grass](../../audio/README.md#movement-and-surfaces)
for the floor and upper bank respectively. Count the steps as grass.
Use the departure surface on a jump and the destination on landing.
Walking off skips push-off. Give confirmed damage priority over footsteps
and bubbles. Can a listener distinguish a fall to firm ground from landing
on grass in a second lap? The bubble sound remains open. Check the same
route muted.
