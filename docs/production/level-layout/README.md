# Side-scroller layout study

**30 December 2026 · Design review · [Open the three comparisons](review.html)**

A hunter walks the same stretch of ground for different reasons. On the way
out they want to see what lies beyond a patrol. Later they want to fight
that patrol repeatedly. On the way home they may want to avoid it entirely.
Design the three journeys together. A perfectly serviceable path through
a room can still make a poor place to stay.

This study uses the Caelbridge expedition at `7768ca8`. A is the playable
layout. B is a spatial experiment on the same ground with the same roster,
movement, combat and connections. No route changes are approved. Start
with **Reedbank B**, compare **Orchard** for variety between neighbours,
and use **Sluice** to challenge the idea that a longer timing window always
makes a better crossing.

**Follow-up · [Walk the blockouts](../../../spikes/03-layout/walk.html).**
Compare the two Reedbank descents, then try the principle in two new
[Reed delta concepts](../reed-delta/README.md#grounds-in-design).
The [walk notes](../../../spikes/03-layout/README.md) cover controls
and verification.

## What the evidence supports

### A route is a sequence of actions

[Smith and colleagues' Tanagra study](https://users.soe.ucsc.edu/~ejw/papers/smith-tanagra-fdg2010.pdf)
links a timeline of player actions to level geometry. Moving a landing
can change the timing of the next action. [Dahlskog and Togelius](https://julian.togelius.com/Dahlskog2013Patterns.pdf)
describe recurring combinations of enemies, gaps, valleys, stairs and paths
in a particular platform game. This is a useful vocabulary for spotting
repetition. It gives no ideal frequency for a pattern in an RPG.

**Application.** Write two lines under the same plan. For an explorer
they might read “spot prey → climb → look back → drop clear”. For a
hunter they might read “approach → draw pair → swing → give ground →
finish → turn”. Mark where the player can put the controller down.
Two rows of differently spaced shelves can produce the same series of
presses. Two identical rows can play differently if a drop now commits
the hunter to a live encounter.

[Yacht Club Games' account of teaching through rooms](https://www.yachtclubgames.com/blog/specter-of-torment-level-design-deep-dive-2-5/)
explains how the designers expose a behaviour, vary the situation and
manage tension. They describe several ways to develop an idea.
For a first visit here, let someone see a patrol turn from safety, try a
crossing with a recoverable miss, then decide whether to approach a second
patrol. On a familiar commute, preserve the option to pass quickly. A
climax on every lap would conflict with [relaxed ordinary hunts](../../studio-direction.md#combat-and-growth).

### Reach, tolerance and the price of a mistake

[The Level Design Book on metrics](https://book.leveldesignbook.com/process/blockout/metrics)
separates measurements of the character from suggested dimensions for the
space. [Yacht Club Games on comfortable jumps](https://www.yachtclubgames.com/blog/specter-of-torment-level-design-deep-dive-5-of-5/)
describes saving some of the character's range for dealing with threats.
[Maddy Thorson](https://www.maddymakesgames.com/articles/celeste_and_forgiveness/)
shows how timing and position allowances in the controller can change
what feels fair. Those allowances vary by game. Keep our fixed jump and
first try moving the edge or the hazard.

[Wehbe and colleagues](https://rinawehbe.ca/wp-content/uploads/p5109-wehbe-1.pdf)
found more errors with smaller targets and higher scrolling speeds in
their experiment. The change with jump complexity was uneven. Their
scrolling task cannot tell us a Switch player's success rate here.
[Research on assisted platform design](https://arxiv.org/abs/1804.09153)
connects platforms by feasible trajectories and samples around a chosen
takeoff. That distinction between a working input and nearby inputs is
especially useful when a monster is moving.

**Application.** For each link, mark three different things.

1. Can the body reach and stay on the next surface in either direction?
2. Which nearby presses, releases and positions still work at different
   patrol phases? Measure both the takeoff and the usable run after landing.
3. What happens on a miss? Compare an effortless lower route, a short
   reclimb, contact and knockback, or a long replay after defeat. A
   narrower optional jump above safe ground may cost less than a generous
   jump straight into pursuit.

### The useful map is the one visible at the decision

[Itay Keren's side-scroller camera survey](https://icewyrmgames.github.io/research/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers/)
shows ways games manage forward visibility, vertical motion and changes
of direction. The lesson for a fixed camera is to place the decision
where the relevant information is already on screen. Check the last
place the player can stop, the airborne view and the first place they can
reverse. A monster just offscreen might be moving towards the landing.

[Team Cherry's account of building an interconnected world](https://www.pcgamer.com/how-to-design-a-great-metroidvania-map/)
describes laying out an initial progression, changing connections and
loosening the order of travel. [The Level Design Book on flow](https://book.leveldesignbook.com/process/layout/flow)
compares the path someone wants to take with the one the space permits.
For this game draw a directed graph from *both* arrivals before choosing
a silhouette. A jump up, a step down and a transfer can have different
reverse routes. A fork needs a reason to remember where it rejoins.

| Arrangement to try | What changes for the player | Failure to look for |
| --- | --- | --- |
| A low road with a raised lookout | Spend time to read the next threat before approaching | Floor already gives the same view and the climb has no other use |
| A bypass spanning a fight | Choose to pass, stop and watch, or deliberately drop in | An ordinary dodge puts a hunter on the bypass or an early drop has no escape |
| A short spur above a return path | Investigate a clue, then drop onto the route home | The detour feels mandatory or the drop strands the player |
| A folded route with a short way back | See where a later path will lead and recognise the junction on return | The shortcut skips the only interesting choice in both directions |
| Two hunting pockets with a quiet join | Alternate between fights, wait for a friend or leave early | Both pockets empty together or survivors cover the join |
| A single exposed crossing | Read the turn, commit, retreat or fight | A safe perch solves the whole crossing or a kill becomes compulsory |

These are design options. Check [travel and discovery](../../design/movement-and-world-navigation.md)
before proposing any new link. Keep secrets out of the first map view.
A town can test the same principles with a service, a through route and
a place to regroup. A trail through an area and a [regional loop](../world-map/journeys.md)
operate at different scales.

### An encounter needs enough ground for what happens after the hit

[The Dead Cells level designer](https://deepnight.net/tutorial/the-level-design-of-dead-cells-a-hybrid-approach/)
describes designing spaces for a purpose, relating population to combat
space and constraining which enemies fit together. For a hand-authored
hunt, count only the ground where a hunter can engage, react and withdraw.
A long approach and a high discovery route add length without adding
melee space. Mark where two patrols can overlap, where an attack reaches
at impact, where a surviving target can follow and where it stops.

A [historical player guide to hunting](https://taintedsouls.darkbb.com/t290-archer-s-where-to-train-guide)
weighs climbing, firing positions, grouping and travel. A [community
rotation tool](https://maplemaps.net/about) lets players compare spawn
positions and skill coverage. These are examples of how particular players
evaluate places. Their rates and character abilities do not transfer.
[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/intermediate/)
also flag repeated and simultaneous input demands. Count the presses a
route asks people to make repeatedly, even when each one is easy.

**Application.** Compare a short back-and-forth hunt, a circuit that comes
back above the first lane and a stationary strategy. Use the same build,
then try a different attack. Record active seconds spent travelling,
fighting, looking or waiting, fresh presses, reversals, contacts and which
targets are alive when the player returns. Look for an easy rhythm players
choose voluntarily. A quiet stretch can be welcome. Ask what it lets them
do. If one position covers everything, test how the room plays when that
position is occupied. Treat shared play as a planning scenario.

## Calibrate the paper plan

These numbers apply to this expedition snapshot. Confirm the
[route files](../../../data/routes/caelbridge/), [tuning](../../../data/tuning.json),
[simulation](../../../internal/sim/sim.go), [camera](../../../internal/expedition/session.go)
and [viewport](../../../internal/view/view.go) before working on another build.

- World pixels start at the upper left. Track centre x and feet y for the
  24 × 48 body. The camera rounds x to the nearest pixel and clamps its
  left edge to `round(x) − 320` within the map. It shows 640 × 306
  above the 54 px strip. Also check live overlays in play.
- At 60 ticks per second the traveller covers 2.5 px per tick or 150 px/s.
  With no obstruction or hit, rise after n ticks is
  `(1760n − 44n(n−1)) / 256` px. Peak rise is 72.1875 px. Jumping
  from y128 leaves only 7.8125 px above the body at the peak.
- Horizontal movement precedes the support check and jump. A fresh press
  after walking clear can fail. One-way tops catch descending feet with
  positive horizontal overlap. Walking off a lip takes the centre past it
  by about half a body. There is no ladder or drop-through input here.
- Use the arc below for an unobstructed jump with direction held. These
  are centre displacements. Subtract the approach setback, gap and desired
  landing margin before spending the remaining distance.

| Destination | Up 48 | Up 32 | Level | Down 32 | Down 48 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Landing tick | 33 | 36 | 41 | 46 | 47 |
| Travel in px | 82.5 | 90 | 102.5 | 115 | 117.5 |

For example, from 24 px inside a lip, rising 48 across a 32 px gap puts
the centre 26.5 px onto the destination. That leaves 14.5 px behind the
body. Press six ticks earlier and the centre is only 11.5 px in. Partial
support still works, but the whole body no longer fits over the top.
The return jump travels 35 px farther. Check for an overshoot.

The [map compiler](../../../internal/expedition/maps.go) expands patrol
centre limits by half the monster width and checks safe centres with the
full player body. An ordinary patrol needs 22 px centre separation for
this clearance, a tough one 32. [Contact](../../../internal/sim/contact.go)
uses a 2 px inset on the player, with strict overlap. Keep that small
allowance in reserve. A hit can add 18 px of shove over 12 ticks.
[Survivors pursue](../../../internal/sim/monster.go) within the horizontal
lane even if the hunter climbs above them. Check the landing after
dropping back in. Inactive hunts freeze, including their respawn clocks.

## Three layout reviews

Run `go run docs/production/level-layout/measure.go` from the repository
root to [reproduce the comparisons](measure.go). The page is a snapshot.
The program uses your checkout's tuning and the study's fixed inputs.
Check the timings and spans again if the baseline has changed.

All B results below are isolated simulation probes. We used the same
default tuning and `sim.World.Step` as A. The program changes one-way tops
on private copies or changes the starting mark, places the traveller with
`World.Arrive` and uses fresh worlds for independent trials. No attack,
protection or skill was used in traversal probes. Existing expedition
tests cover A. The [movement study](../../../spikes/03-layout/README.md)
also tries the Reedbank inputs on B in isolation. See the [original plan](../caelbridge-expedition/layout.md)
and [practice controls](../caelbridge-expedition/playtest.md).

### 1 · Reedbank Trail — where does a natural descent end?

**Keep the discovery climb. Try a longer landing before the last Dewclaw.**
The first two separate fights teach spacing. The high bank offers a
discovery. The last shelf is a good place to read the third patrol.
The [working replay](../../../internal/expedition/reedbank_test.go)
stops at x1631 on the floor before jumping. A player who keeps walking
comes down inside potential contact instead.

B shortens shelf four from [1312,1472) to [1312,1408) at y176 and pulls
shelf five from [1504,1616) to [1440,1552) at y224. The 32 px gap stays.
The final patrol still travels from x1674 to 1878.

| Start 24 px inside the last lip, hold right | A · current | B · earlier descent |
| --- | ---: | ---: |
| Walk off, unhit landing x on tick 32 | 1672 | 1608 |
| Patrol phases with contact by that landing | 101 / 876 | 0 / 876 |
| Jump immediately, unhit landing x on tick 47 | 1709.5 | 1645.5 |
| Patrol phases with contact by that landing | 168 / 876 | 0 / 876 |

For each row wait 0 through 875 ticks on the shelf before starting. The
patrol takes 408 ticks each way and pauses 30 at either end. Count a hit
through first floor contact, then stop. These counts describe the specified
inputs across a patrol cycle. They cannot predict human failure rates or
safety after continuing forward. Even B's running jump has only 6.5 px
until the conservative clearance limit x1652. A later takeoff eats that up.

**Can I stop here?** Now keep holding right after touchdown, then release
and wait another full patrol cycle. On A all 876 walk-off trials take a hit
by the end of the pause, even on immediate release. With B, holding for
18 more ticks (0.30 seconds) ends at x1653 without a hit in any trial.
At 19 ticks, all 876 take a hit by the end of the pause. After a jump the
same boundary is three ticks versus four. The extra space chiefly helps
someone who simply walks down. Recommend B for the next controller test.
Keep the planned standing point inside x1652 for full-body clearance.

**Cost.** From B's x1528 the camera ends at x1848, hiding the last 40 px
of the patrol body range. A shows the full range from x1592. B restores
that view at x1568 on tick 16 of the short walk, just after the feet
leave the lip. If seeing the full range from a standstill on the shelf
is essential, keep A for now. On return, the ground at x1964 gives the
full view on either layout.

**From the pier to the willow.** In [the walkthrough](../../../spikes/03-layout/walk.html#reedbank),
pick **Full trail**. Count from the first movement tick after the initial
idle tick. A jumps from shelf four at 541 and lands on the last shelf
at 587. On B that same press comes in midair and has no effect. The
traveller steps down naturally, landing on shelf five at 547. At 589
both cameras show the whole patrol range. A is still standing. B is
already falling. Both reach the same pause at x1631, then the orchard
exit without contact. The existing [last-bank check](../../../internal/expedition/reedbank_test.go)
expects grounded feet at x1583 on tick 595. B is airborne there.
Resolve that tradeoff with the owner before changing a playable route.

**Repeated hunt.** The second and third patrol centres at spawn are 1232 px
apart. The direct walk takes about 8.2 seconds, longer than the ordinary
five-second respawn. The first pair are only 224 px apart. A hunter may
prefer to turn around at the second. Both layouts keep this choice.
Check where someone actually spends five minutes before filling that gap.

### 2 · Bellfruit Orchard — should the high route demand another climb?

**Try a long middle shelf for frequent travellers.** Both neighbours currently
offer a five-shelf arch. In Orchard the payoff is choosing whether to meet
the pair below. B keeps the y208 outer shelves and replaces the middle
three with [384,896) at y160. This makes one long observation deck. It
keeps the ground fight, optional inspection at x518 and both exits in place.

From x192 hold right, press jump immediately and jump again from x329.5.
A also jumps from x489.5. Let the body walk off the remaining edges. Both
reach the floor at x1112. Reverse from x1088, jumping again from x950.5
and, for A only, x790.5. Both reach x168. The same 368 ticks of lateral
travel take three jump presses on A and two on B in each direction.
The moving body catches the lower tops on descent without jumping.
The B shelf sits 96 px above the floor, beyond a single jump from below.

**Cost.** B removes the crest and two openings to drop through. The
[practice attack](../../../internal/expedition/orchard_test.go) hits both
dormice from x506 at tick 164. The retreat to x476 at tick 176 buys
space, but remains inside the pursuit lane [352,768). From overhead, try
to join this fight deliberately. On B the player may have to double back
to an end. Keep A if people enjoy choosing when to drop in more than they
value the calmer crossing.

**Repeated hunt.** A separate 1,800-tick control used the current Orchard
practice world. Hold right for ticks 1–164, hold basic attack from tick
156 through 1800 and give no further movement input. The hunter took
eight contacts, defeated six and spent 435 ticks with both absent.
Knockback moved the hunter to x542. This deliberately simple stationary
attempt tests the position. It says little about an active player's
efficiency. B leaves this floor-only behaviour unchanged. Test a hunter
who retreats and returns as well as a traveller who never attacks.

### 3 · Hollow Sluice — what does a longer timing window cost?

**Keep the current takeoff marks for now.** The upper watch point at
x464 sees the complete ram range. The lower approach lets someone turn
back before jumping. At the east end the lookout is a turnaround, with
no further exit. B brings each suggested launch 10 px closer, from
x496 / 784 to x506 / 774. Extend the declared waiting areas up to those
centres in the trial. Leave the ram and actual floor unchanged.

| Start relative to suggested mark | A · delay ticks that clear | B · delay ticks that clear |
| --- | ---: | ---: |
| 5 px farther from the ram | 0–15 | 0–28 |
| On the mark | 0–22 | 0–35 |
| 5 px closer | 0–28 | None tested |

Face the crossing. Wait for the near turn at tick 414 from the west or
123 from the east in a fresh world. For each additional delay 0–45, jump on
the first of 128 ticks holding toward the far bank. Count zero hits.
Both directions gave the same windows. The [existing boundary test](../../../internal/expedition/sluice_test.go)
also checks the west-side change from 100 to 75 HP at delay 23 on A.

B gives 13 more ticks, about 217 ms, at the exact mark. At x511 the
separation from the paused ram is just 37 px. Four steps forward reduce
that to 27 px while the feet still lack 30 px of rise. A player two
walking ticks too close can clip the ram on ascent. If players stop
accurately but routinely react late, test the intermediate x501 / 779
before narrowing the approach further.

## Run the review

1. Open [the comparison](review.html) locally. Switch between the full
   route and the player's view. Drag **Follow route** or use the arrow
   keys to step through the move. Try the return trip on Orchard. The page
   illustrates recorded cases and schematic trajectories.
2. Run `go test -count=1 ./internal/expedition ./internal/sim` from the
   root for the **current** route. Use `make reedbank`, `make orchard`
   or `make sluice`, then **V**. Orchard and Sluice practice starts grant
   a skill. For a level-zero trip, start on Reedbank and travel normally.
3. Following [blind playtest guidance](https://book.leveldesignbook.com/process/blockout/playtesting),
   give a destination before revealing the diagram. Try “Reach the lookout
   and come back. Stop wherever you would like to hunt.” Record the first
   unprompted route, where the player pauses and what happens after a miss.
   Afterwards ask where they expected to land and what changed their plan.
4. For a playable A/B trial, use separate blockouts, alternate order across
   players and keep tuning, spawn state and goal fixed. Check the shortest
   return, a missed jump, an attempted retreat after a hit and five minutes
   of hunting. Record device and display. Human comfort, first-time
   understanding and physical controller results remain open for all three.

For a new brief use the [shared level design skill](../../../.claude/skills/level-designer/SKILL.md)
and [studio handoff](../README.md#design-a-new-area). These comparisons
do not commission new areas or settle any regional links.
