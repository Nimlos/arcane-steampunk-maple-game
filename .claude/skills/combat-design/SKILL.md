---
name: combat-design
description: Design or review how a player attack or active ability feels in Arcane Steampunk. Use for new combat skill concepts, move briefs, or diagnosing responsiveness, weight, hit feedback and fatigue during repeated hunts.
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
  blocking, target selection and repeat hits. Describe the gain and the
  exposure it creates. Consider who survives and pursues. For a defensive
  ability, describe the threat it answers and what gets through.
- **Animation and feedback.** Put body pose, effect, sound and target
  response on the same timeline. Use a distinct silhouette and direction at
  640×360. Give a miss its own readable finish. Tie impact cues to confirmed
  outcomes, including late hits, blocks and defeats. A visible flinch can
  suggest force without changing stagger, displacement or collision.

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

Use [the three playable references](../../../spikes/02-combat/README.md)
with `make combat-study`. Compare a single confirmed blow with Heavy Strike,
instant group coverage with Palm Wave, or a changing path with Brass Disc.
Hide the result with H, predict who took damage, then check the replay
with T. For a new skill, name the player choice that justifies adding it.

Use the [playtest starts and controls](../../../docs/production/caelbridge-expedition/playtest.md)
when relevant. Check the move in motion, in a crowd, muted and with personal
effects reduced. Compare the first use with several minutes of hunting.
Ask what hit, which threats remain and when the player felt able to act.
Report what was measured separately from what still needs a player.

End with a recommendation, the key tradeoff and a playable check. Keep
concepts and critiques in the conversation unless the owner requests a
deliverable. Route changes to system design documents through
`$game-direction` with the owner.
