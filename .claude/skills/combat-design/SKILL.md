---
name: combat-design
description: Design or review how a player attack or active ability feels in Arcane Steampunk. Use for new combat skill pitches, move briefs, or diagnosing input timing, weight, misleading hits, projectile readability and fatigue during repeated hunts.
---

# Combat design

Start with the choice the move gives the player. Describe when they would
reach for it, what they do with the controller and what tells them it worked.
Give a situation where another move wins. For a complaint about feel, start
with the moment the player describes and compare it with a familiar move.

Check [studio direction](../../../docs/studio-direction.md#combat-and-growth)
for the full game and [combat](../../../docs/design/combat.md) for the
playtest. Keep ordinary hunting relaxed. Reserve demanding timing for
deliberate choices. Distinguish settled rules, current tuning and proposals.
Use [the research and worked example](../../../docs/production/attack-feel.md)
for techniques and experiments. Verify current numbers before reusing them.
For power, mana sustain, hunting pace or build tradeoffs, use
[combat balance](../combat-balance/SKILL.md).

## Choose a reference by the question it answers

For a pitch, borrow a principle from the
[three playable references](../../../spikes/02-combat/README.md) and say
how the new move changes the player's choice. The trial effects and disc
live in the study. Its timings, damage and mana costs are examples.

| Question | What the reference does | What to try on a new move |
| --- | --- | --- |
| How can one hit feel heavy? | **Heavy Strike** draws the brass catches together at the fist. Only a hit breaks the band at the victim. The arm finishes even on a miss. | Keep the controls and damage fixed. Try concentrating the release at the contact point. Can the player pick out one struck enemy beside an untouched one? |
| Where did the attack reach? | **Palm Wave** shows the whole sweep on the damage check. It fades at the release position as the hunter runs on. Each victim flashes independently. | Run through the last reachable position and repeat just outside it. Can the player tell which survivors will chase? |
| What can I still change after release? | **Brass Disc** follows the hunter on its return. A hooked rim shows the new direction even with the trail off. | Compare standing still with moving to redirect the return. Change the second target's height and check the landing under pursuit. |

For a different ability, ask what the player needs to predict. For example,
a guard can show the brace on every accepted press. Reserve the shield
recoil for an absorbed blow. Try bracing into empty air, absorbing a hit
and letting one through.

## Design a move

For a pitch, give the player choice, a memorable gesture, the payoff and
the main risk. For a buildable brief, describe one use from press to the
next legal action. Include the relevant details below.

- **Input and commitment.** Specify tap, hold or release, facing, movement,
  jumps, landing and interruption. Say when a cost is paid, what a rejected
  input communicates, and whether a held or early follow-up counts.
- **Timing.** Mark the accepted input as tick 0. Show a response then.
  Give preparation, active ticks, follow-through and the first legal action
  after a hit or miss. Separate recovery from cooldown. For ranged moves,
  separate release, travel and impact. Label trial values and explain the
  comparison behind them.
- **Targets and payoff.** Define the shape relative to the body, terrain
  blocking, target selection and repeat hits. For a second hit, say what
  earns it. The disc must leave a target and re-enter on the return.
  Describe the gain and the exposure it creates. Consider who survives
  and pursues. For a defensive ability, describe the threat it answers
  and what gets through.
- **Animation and feedback.** Put body pose, effect, sound and target
  response on the same timeline. Give the move a distinct silhouette.
  Say what each effect follows as the player moves. Keep a live projectile
  visible with personal effects off. Separate a harmless trail from the
  part that can still hit.
  Give a miss its own readable finish. Tie impact cues to confirmed
  outcomes, including late hits, blocks and defeats.

For example, a sweep can make one rushing sound even on a miss. Show a
local reaction on each struck creature. Keep an untouched neighbour readable
and preserve the cue for the Traveller taking damage. See the
[animation guide](../../../docs/art/animation-guide.md#combat-and-reactions)
and [audio guide](../../../docs/audio/README.md#shape-the-sound).

## Diagnose an existing move

For an apparent hit that dealt no damage, compare the moving and stationary
cases in the [Palm Wave study](../../../docs/production/attack-study/README.md).
Check whether the visible edge still advances after damage has resolved.

Trace one concrete input through [tuning](../../../data/tuning.json),
[swing resolution](../../../internal/sim/attack.go),
[presentation](../../../internal/travellerview/travellerview.go) and
[sound events](../../../docs/audio/playback.md). Check the relevant mode
and tests. Compare when the game accepted input, when contact was possible,
when it actually resolved and when control returned. At 60 ticks per second,
convert ticks to milliseconds with `ticks × 1000 / 60`. Recovery ticks in
the current swing data count from the start of the swing.

Identify the most likely cause and one observation that would disprove it.
If a strike feels weak, try changing the victim's recoil pose while keeping
damage and timing fixed. If a miss feels unfair, inspect the last reachable
position and the next step outside it before changing reach or active ticks.
Treat hitstop as an experiment. Specify which actors, timers and inputs it
affects, compare with zero and avoid stacking a pause per target.

## Check the result

Choose the smallest comparison that answers the question. Use matched
inputs and change one variable at a time. For presentation changes, verify
that targets, damage, resource use and next legal input stay the same.
For mechanics changes, state the intended difference and test both sides
of its boundary.

For hands-on comparisons, run `make combat-study` from the repository root.
Choose **1**, **2** or **3** and cycle setups with **C**.
Hide the verdict with **H**, play at full speed with **L**, predict the
result and reveal it with **H**. **T** starts a fixed demonstration from
reset. For a disputed moment, pause with **P**, press **T** for tick 0 and
step with the period key. **B** swaps the drawings on the same tick for Heavy
and Palm. Try *Lineup* for target choice, *Just in* and *Just out* for
reach, or *Crossing* and *Low pair* for a redirected disc.

Use the [playtest starts and controls](../../../docs/production/caelbridge-expedition/playtest.md)
when relevant. Check the move in motion at 640×360, in a crowd, muted and
with personal effects reduced. Compare the first use with five minutes of
hunting. In the study, **M** mutes sound and **F** cycles effect strength.
Ask what hit, which threats remain and when the player felt able to act.
Report what was measured separately from what still needs a player.

End with a recommendation, the key tradeoff and a playable check. Keep
concepts and critiques in the conversation unless the owner requests a
deliverable. Route changes to system design documents through
`$game-direction` with the owner.
