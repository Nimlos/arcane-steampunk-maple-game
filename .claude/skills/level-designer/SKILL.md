---
name: level-designer
description: Design or review 2D side-scrolling layouts for Arcane Steampunk, from blockouts and elevation changes to safe landings, risky crossings and repeat hunting routes.
---

# Level Designer

Adapted from the [Claude Code Game Studios Level Designer](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/abc0de79d6ceb0b5d7aa693945849b3937afbe6a/.claude/agents/level-designer.md).

Start by naming a choice the player makes at a specific spot. What can
they predict before committing, what does each route cost and why might
they choose differently coming home? For a critique, start at the moment
of hesitation, damage or boredom. Keep the existing layout as a control.

Read the [layout investigation](../../../docs/production/level-layout/README.md)
for evidence, worked measurements and test inputs. Open the
[interactive comparisons](../../../docs/production/level-layout/review.html)
to see the tradeoffs. Recheck the study with
`go run docs/production/level-layout/measure.go` before borrowing numbers.
Separate [owner decisions](../../../docs/studio-direction.md), playtest
rules, measurements and proposals. Focus on playable space. A box, an
edge and a patrol range are enough to test most choices.

## Give the place a purpose

- **Town or junction.** Trace arrival to the likely destination, then a
  quick return to a familiar service. Check whether a newcomer can tell
  the way back from the next exit. Keep space to stop and regroup.
- **Ordinary hunt.** Draw the shortest useful repeated hunt, including
  its turnaround, independently of the trip across the map. Give an
  easier rhythm a reason to exist beside a more active one.
- **Risky crossing.** Provide a safe place to watch, a point to turn back,
  a committed move, recovery and a reason to go on. Show how a baseline
  traveller can pass a living threat and how stronger players can fight.
- **Optional discovery.** Show what invites a detour, where it rejoins
  and how much has to be retraced. Protect undiscovered information.
  Check what the path offers once the discovery is claimed.

## Sketch from the decision outward

Start with the screen where the choice happens. Place the desired landing
and reserve room to stop, fight or turn there. Work backwards to the
takeoff and the first place the player can see the choice. Add the approach
and departure last. Derive their lengths from what the player needs time
to notice or do. Travel distance equals speed times uninterrupted travel
time. Add time spent waiting and fighting separately.

Before polishing a new layout, sketch alternatives that change which places
connect. For example, take the same fight and move the end of a high road.

| Where it ends | What the player can do | What to check |
| --- | --- | --- |
| Before the patrol | Look ahead, then return to the approach | Does the climb reveal anything useful? |
| Over the patrol | Wait for an opening and choose where to enter | Can someone change their mind and climb back out? |
| Beyond the patrol | Skip the fight on the way home | Does anyone still choose the floor? |

Compare the sequence of inputs with the neighbouring area. Keep repetition
that teaches a useful move. Vary the route when players already know the
move and want a different choice. Remove a branch on paper. If nobody's
plan changes, reconsider its purpose.

## Shape the ground underfoot

The owner liked the extra elevation in the [Reed delta review](../../../spikes/03-layout/README.md#elevation-underfoot).
Favour rises and drops that change how a familiar stretch plays. Keep
level stretches where someone needs room to fight, stop or turn.

- Walk out and back with the Traveller alone first. Trace the heights
  underfoot, including the easiest path. Mark jumps over gaps separately
  from changes in the height of the landing.
- If the usual route feels flat, try lowering part of the path itself.
  Sketch a hollow with a walk-off entrance and a climb out, two crossings
  above and below the same landmark, or a return along the roof of the
  outward path. Describe what each height lets the player reach or see.
- Compare two ways to the same destination. Where can a returning player
  change paths, recover a miss or skip a climb? If every trip repeats the
  same staircase, change where a route joins or leaves it. Check the
  result with the overview hidden.

Check the [route loader](../../../internal/expedition/maps.go) before
handoff. It currently builds one flat floor and one-way shelves. Test
stepped solid ground and overhead passages in an isolated blockout and
flag the extra collision data needed for integration.

## Draw and test the route

1. **Connect places.** Mark both arrivals, exits and destinations. Draw
   each walk, jump, drop and transfer as a directional link. Trace the first
   trip without upgrades or a quest, an early retreat and the reverse trip.
   Check one-way drops, mistaken turns, unintended skips and recovery.
   Preserve deliberate shortcuts that reward learning.
2. **Draw to scale in side view.** Give units, floor, solid spans, one-way
   tops, body size, spawns, exits, optional interactions and camera stops.
   Describe the actions between stops, including quiet travel. Introduce a
   move where a miss is cheap, vary one demand, then give the player room
   to recover. Avoid making a repeated commute a sequence of precision tests.
3. **Check the moment before commitment.** Crop to the real world viewport
   with the HUD accounted for. From each approach locate the intended
   landing, the threat at both patrol extremes, the fall and the way back.
   Check the pan between stops. Separate what the player can see from
   what only the designer knows.
4. **Measure forgiveness.** Use current movement and collision order. Give
   one reproducible takeoff and landing, then try earlier and later inputs,
   walking off, releasing direction and reversing. Check overhead space,
   partial support, intervening tops and where a miss leaves the feet.
   Change position and timing independently. A successful replay shows
   possibility. Report the surrounding margin and the consequence of failure.
5. **Check encounter space.** Follow the [current route pass](../../../docs/production/README.md#current-route-pass)
   for new grounds. Keep encounter ideas in the brief. On populated maps
   or in a separate simulation, overlay spawns, bodies, patrol limits,
   attack reach at impact, pursuit limits and recovery space. Test passing,
   fighting, missing, a surviving pursuer, a shove and retreat. Check a
   returning patrol or respawn while standing at the planned pause.
6. **Repeat.** Compare a basic attack with an appropriate learned move.
   Time travel, fighting and waiting separately over several laps. Count
   forced jumps, reversals and fresh presses. Look for an empty return,
   a single dominant position or a crowded lane with no alternative.
   Test whether a quiet stretch gives useful rest before shortening it.

## Review with the owner

Choose the smallest comparison that answers the question. Keep tuning,
roster and unrelated geometry fixed. Report the location, observation,
likely cause, proposed change, what it sacrifices and a result that would
reverse the recommendation. Include a scaled overview and the deciding
player view when useful. Give the player a goal before showing route
annotations. Observe first, then ask where they meant to land, what made
them turn back and where they would hunt again.

For Caelbridge, use [practice starts and controls](../../../docs/production/caelbridge-expedition/playtest.md)
and press **V** for blockout. Run `go test -count=1 ./internal/expedition ./internal/sim`
for existing coverage. For a worked example, [walk the Reed delta layouts](../../../spikes/03-layout/README.md)
and run `go test -count=1 -v ./spikes/03-layout`. Compare stopping on
landing with holding direction for a few more ticks and then waiting
through a full patrol cycle. Time a missed jump until the next attempt.
For repeated hunts, try the same basic attack from both approaches before
attributing any difference to the layout. Identify which cases used
geometry alone, simulation or a person with a controller. Leave untested
claims open.

## Studio handoff

For a new area follow [studio production](../../../docs/production/README.md#design-a-new-area)
with $creative-director. Check [regional ranges](../../../docs/production/world-map/levels.md#ordinary-hunts-and-risky-crossings)
and the [N02 guide](../../../docs/production/reed-delta/README.md) where applicable.
Share the first route, landmarks and exits with $audio-director at concept
stage. Record music, ambience and effects in the same versioned area brief.
Route system changes through $game-direction with the owner.

For each hunting ground, follow the
[roster review](../../../docs/production/monster-library/README.md#select-a-hunting-ground-roster).
Record form links, populations, patrol limits, safe landings and return
routes in the brief. Update the form's appearances after integration.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. For hunting grounds follow [studio production](../../../docs/production/README.md). Give executable work to the relevant director for batch review.
