# Splitwater Levee

[First visit](../../../spikes/03-layout/walk.html#splitwater-blind) · [Walk this layout](../../../spikes/03-layout/walk.html#splitwater) · [Controls and checks](../../../spikes/03-layout/README.md)

**Layout proposal 1 · 30 December 2026 · [Reed delta, N02](../reed-delta/README.md)**

> Find both ways out, come back to where you started and show where
> you would spend the next five minutes hunting.

Give that goal before showing the plan. **Would you recognise the safe way
home when it changes height?** Arrive on a dry island where the river
forks. On the left the sheltered path runs over the fight. On the right
it runs underneath. Walking off the island puts both choices within reach
without committing the player to a hit.

Try this for **hunter levels 1–3**, overlapping Bellfruit Orchard at 1.
A hunter who finds the orchard busy can practise against a pair here or
take on two isolated targets. A traveller can cross either arm without a
kill, job or quest. Keep the [southeast bank](../world-map/caelbridge-sites.md)
wild and Glasswater Landing safe. All three trail links are possibilities.
The current expedition still caps at level 1.

## Plan

```text
             reed mat                              stone span
 y192       ────────────────                 ─── one ─ rest ─ one ───
 y240  WEST                  HOME ISLAND                              EAST
 y288        paired hunt                           quiet path
```

The sketch shows connections. The dimensions below use world pixels,
16 px tiles, y increasing down and a 1664 px width. Rectangles give
left, top, right and bottom, excluding the right and bottom edges.
One-way tops give left, right and y.

| Ground | Collision |
| --- | --- |
| Continuous bed | Solid [0,288,1664,368] |
| West bank, island, east bank | Solid [0,240,160,288], [720,240,880,288], [1504,240,1664,288] |
| West mat | One-way [208,672,192] |
| East span | Solid [944,192,1440,208] with one-way tips [928,944,192] and [1440,1456,192] |

| Possible link | Tap Up at x | Arrive at x |
| --- | ---: | ---: |
| Home island to a side trail from Reedbank | 752 | 800 |
| West bank towards the orchard | 48 | 96 |
| East bank towards the inland reeds | 1616 | 1568 |

All three use feet y240. Allow a fresh Up press within 16 px while
grounded there. The proposed discovery is the old high-water line
under the east span at x1192. Find it by taking the low path. On a
later visit, the same coordinate overhead marks a break between fights.

## The two hunts

Use four ordinary [test bodies](../../../data/tuning.json) in the order
below. Patrol limits are inclusive centre positions. Each lane spans its
limits plus 10 px at either end through the full height of the map.

| Pocket | Feet y | Limits | Spawn x |
| --- | ---: | --- | --- |
| West pair in one lane | 288 | 352–560 | 384, 528 |
| Near single | 192 | 1040–1126 | 1080 |
| Far single | 192 | 1268–1354 | 1312 |

**West.** Walk down, let the pair close, swing and retreat. At x640 the
640 × 306 view shows the whole patrol and the island. From the low bed,
jump back up the 48 px step. A dodge here cannot catch the mat 96 px
above. Try the mat on the next visit to see the fight before joining it.

**East.** Jump up to attack the singles in succession. Stop at x1192
between them and look both ways. The full body fits clear from x1148
through x1246. To leave an uncertain approach, reverse before
the first encounter and walk back onto the island. The solid span keeps
the 80 px passage underneath clear. Its flexible tips let a walking
traveller drop below the span without catching a shoulder.

### Room to change your mind

These are isolated [Go simulation](../../../internal/sim/sim.go) trials
at `7768ca8`. Start each row fresh, hold the direction from tick 1 and
tap jump only on the indicated tick. The last column counts extra ticks
of travel at 2.5 px per tick after landing, keeping the full body at
least 22 px centre to centre from the closest possible patrol.

| Approach | Jump | Landing x, y | Tick | Extra ticks |
| --- | ---: | --- | ---: | ---: |
| Island left | Walk | 665, 288 | 54 | 33 |
| West bank right | Walk | 216, 288 | 48 | 45 |
| Island right | 27 | 947.5, 192 | 59 | 28 |
| East bank left | 20 | 1438, 192 | 52 | 24 |

Reverse immediately on landing. A jump back from either low landing or
a walk back from either high one reached the starting bank without
contact. Compared with [Reedbank B](../level-layout/README.md), even
the shortest of these four approaches gives more time to stop.
These margins describe the listed inputs.

**A late jump changes the result.** Test each jump tick from 1 to 40
with direction held. From the island, ticks 15–36 reach the high path
on either side. From either outer bank the window is 9–30. Other
presses land low. The last possible jump onto the east span leaves
19 extra ticks from the island but only **14 from the east bank**.
That is the approach to watch on a return visit. If travellers keep
getting caught there, try pulling the far patrol's outer limit in by
one tile. Check the hunter can still engage it from the east.

### Reach the exits

From each arrival hold direction throughout. Every row ended on the
other exit's terrace within activation distance, at 100 HP with all
targets alive. Each is a fresh run. The two high east runs depend on
patrol timing.

| Trip | Route | Jump ticks | Total ticks |
| --- | --- | --- | ---: |
| Island → west | Over pair | 27 | 301 |
| West → island | Over pair | 20 | 263 |
| Island → east | Under span | 268 | 326 |
| East → island | Under span | 262 | 326 |
| Island → east | Over singles | 27, 110, 185 | 326 |
| East → island | Over singles | 20, 100, 171 | 326 |

### Stay for another lap

Use separate level 1 practice builds at x800 without equipment or
allocated attributes. Count ticks from 1 each lap, keep the same world,
and release unlisted controls. These examples show two rhythms with
the existing respawn rules. They give no estimate of real player rates.

- **West, Sweep.** Hold left 1–116 on lap one, then 53–116 on later
  laps. Tap Sweep at 108, 132 and 156. Hold right 165–228 and wait
  through 464. Three laps gave six defeats and ended at x670 with
  full HP and MP. Waiting took over half of each lap. Staying at the
  kill site x510 instead cost 10 HP on the first respawn at tick 464.
- **East, Heavy Strike.** Hold right 1–113, jump at 27, tap Heavy at
  105 and basic at 129. Hold right 141–219, Heavy at 211 and basic at
  235. Return left 244–435. On later laps shorten the second approach
  to 141–203, Heavy at 195, basic at 219 and return left 228–403.
  Each lap lasts 437 ticks. Four laps gave eight defeats and ended
  at x800 with full HP and MP. The second single returns out of step
  with the first. Watch where it pauses on the next approach.

### Five minutes on each arm

The [hunt tests](../../../spikes/03-layout/hunt_test.go) count fresh
jump and attack presses, including learned skills. Movement counts
ticks with a horizontal direction held, including during attacks.
Keep the same world running for 18,000 ticks from arrival. Include
the last partial lap. All four scripts finished without a hit.

| Level 1 strategy | Defeats | Jump or attack presses | Moving ticks |
| --- | ---: | ---: | ---: |
| West laps with Sweep | 78 | 117 | 5,044 (28%) |
| East laps with Heavy Strike and basic | 82 | 206 | 14,547 (81%) |
| West, stay at x590 with basic | 35 | 105 | 84 |
| East, stay at x1010 with basic | 29 | 87 | 84 |

The first two use different skills. West offers time to rest. East
keeps the player moving for a similar number of defeats. To isolate
the approach, repeat with the same basic attack. From the island walk
for 84 ticks towards the chosen arm, jumping at 27 only for the bridge.
Stop 30 px outside the nearest patrol endpoint. Tap basic when idle
and a live target on the same level is within 50 px ahead. Both
positions support a quiet hunt. The east position cannot reach the
second single. Moving brings a second target into play.

**Watch for a dull wait.** If hunters abandon the west pocket after
the first clear, test a shorter return to the other hunt before
changing respawn timing. If a newcomer expects the overhead route
to stay safe across both arms, check where they first noticed the
upper patrol. Repeat from the opposite bank with the map hidden.

## Audio

Proposal for a later listening pass. Keep the Reedbank loop continuous
on the home trail and through fights. Fade with local ambience on either
outer transfer, reversing the transition on return. Let the wind move
through hollow reeds on the west and draw out the water ticking under
the east span. Keep the island quiet between those sounds.

Reuse the [firm and grass contacts](../../audio/README.md#movement-and-surfaces)
for the bed and stone versus the mat, grassy tips and banks. Play a
push-off only on a jump and a landing on the actual receiving material.
Reserve impact for a confirmed strike and damage for lost HP. On a second
pass ask whether the player can pick out a landing between two hits.
No sound plays in this layout study. The underpass ambience remains open.

## Review status

The name, place, range, geometry, discovery, links and sounds await
review. Keep form selection and enemy levels for the
[separate roster review](../monster-library/README.md#select-a-hunting-ground-roster).
The study uses solid tiles directly. The current [route loader](../../../internal/expedition/maps.go)
builds one continuous flat floor with one-way shelves. Integration,
travel, discoveries, hardware play and player comfort remain untested.
