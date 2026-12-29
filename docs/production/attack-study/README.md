# When does a skill feel like it connected?

Second research round, 29 December 2026 · [First round and move brief](../attack-feel.md)

**Start with Palm Wave.** It deals damage in one instant, then a bright wave
moves through the world. The enemy can flash before the wave reaches it.
The wave can also pass over an enemy the attack missed. A player might
reasonably read that wave as a projectile. We can demonstrate the timing.
We still need players to tell us how they interpret it.

[Compare a hit with a miss, one tick at a time](palm-wave.html).
Start at tick 8, jump to 18, then turn personal effects off and compare again.
The page reads the local project art and works offline inside the checkout.

**Playable follow-up.** Run `make combat-study` for the
[three reference attacks](../../../spikes/02-combat/README.md). Select
**2**, tap **C** five times to reach *Just out*, then press **T**.
Toggle **B** to compare the two waves on the same paused tick.

This note separates measurements in the playtest, experiments with people in
other games and design proposals. The [combat rules](../../design/combat.md)
and [studio direction](../../studio-direction.md#combat-and-growth) still govern play.

## What our game actually does

### A moving sweep

Palm Strike is called Palm Wave in the UI and Sweep in code. The player
moves 2.5 pixels per tick. The damage area starts at the player's centre
and ends 64 pixels beyond their front edge, 76 pixels from the centre.
The simulation checks for positive overlap **once**, after movement on
tick 8. The effect stays attached to the moving player.
See [tuning](../../../data/tuning.json), [resolution](../../../internal/sim/attack.go),
[pose selection](../../../internal/travellerview/travellerview.go) and
[draw order](../../../cmd/game/traveller.go).

In the figure, both runs start on level ground with one ordinary Dewclaw
pinned to its patrol point. The initial gaps between bodies are 84 and
86.5 pixels. The press is tick 0 and includes the first movement step.

| Tick | First run | Second run |
| --- | --- | --- |
| 8 · 133 ms | 2.5 px of overlap. HP drops from 30 to 20 and the target flashes. | Edges touch. HP stays at 30. Both casts have spent 6 MP. |
| 9 · 150 ms | The target is staggered. | The target is now within reach. The check is over. |
| 18 · 300 ms | Wave and creature share 16 pixels. | Wave and creature share 22 pixels. There is still no hit. |

The flash and the advancing wave are two different signals. The target
flash remains at 0% personal effects. Our first question is whether the
wave competes with an otherwise accurate signal.

### Does this also happen against a roaming target?

We ran **164 distinct approaches** with the actual simulation and animation
clocks at revision `30f5cea`. We tested 41 initial gaps from 64 through
104 pixels in one-pixel steps, both player facings, and an ordinary enemy
walking toward or away from the player. We deliberately sampled the edge
of reach. The counts below describe these cases only.

For each approach we counted the largest number of nontransparent pixels
shared by the wave and creature in any one tick from 9 through 20, excluding
the hit flash. Tick 20 is the last moving pose common to hits and misses
before a missed cast can restart. We checked three thresholds because
a single stray pixel may be invisible in play. These thresholds have no
established perceptual meaning. Hits and misses come from the simulation.

| Situation after the check | Cases | At least 1 shared pixel | At least 10 | At least 20 |
| --- | ---: | ---: | ---: | ---: |
| Keep walking, hit | 90 | 90 | 76 | 56 |
| Keep walking, miss | 74 | 42 | 20 | 8 |
| Stop after tick 8, hit | 90 | 2 | 0 | 0 |
| Stop after tick 8, miss | 74 | 0 | 0 | 0 |
| Keep walking, measure wave from release point, hit | 90 | 2 | 0 | 0 |
| Keep walking, measure wave from release point, miss | 74 | 0 | 0 | 0 |

Stopping after tick 8 is a control. All 164 damage outcomes stayed the same.
The last two rows are a geometry calculation on the moving traces. Holding
the effect at release would remove the late overlaps on misses, but also
88 of 90 on hits. Simply detaching the wave looks like a poor first experiment.

**Recommendation.** Keep the instantaneous group strike for the first trial.
Try a broad, short pressure pulse on tick 8 that reaches the far edge and
quickly breaks into fading wisps. Keep each confirmed flash. Compare with
the present wave at the same hit timing, cost, reach and sound. A travelling
attack is also plausible, but it changes who gets hit, when pursuit starts
and whether an enemy can move into the attack. Test that as another move.

### What changed with the playable pulse?

We ran the same 164 approaches with the
[new drawings](../../art/studies/palm-pressure/README.md). The pulse opens
to its full width on tick 8, including near the floor. It recedes at the
release point while the Traveller keeps moving. The original effect follows
the Traveller. Both versions use the very same hit records and target flashes.

| Wave pixels shared with a moving Dewclaw | Cases | At least 1 | At least 10 | At least 20 |
| --- | ---: | ---: | ---: | ---: |
| Hit on tick 8, original | 90 | 0 | 0 | 0 |
| Hit on tick 8, trial | 90 | 88 | 74 | 68 |
| Miss on tick 8, either version | 74 | 0 | 0 | 0 |
| Hit, peak over ticks 9–20, trial | 90 | 52 | 28 | 13 |
| Miss, peak over ticks 9–20, trial | 74 | 0 | 0 | 0 |

The original drew over the creature after **42 of 74 misses**. In these
same misses the trial never did. Even the trial leaves two confirmed hits
with no shared pixels on tick 8. Keep the independent flash for every hit.
This tests the timing and placement of visible pixels. To judge whether
people read the hit more reliably, ask them before revealing the outcome.
The new pulse changes both timing and shape, so the comparison alone
cannot tell us which change helps.

### What can feel like a dropped press?

A separate simulation check approached each move's own edge on ticks 8–12
in both directions, then tested fresh taps and holds one tick before, on
and after recovery with enough MP. The results match the
[input rules](../../../internal/sim/sim.go), [skill timing](../../../internal/sim/skill.go)
and [HUD](../../../internal/hud/skill.go).

| Observation | First thing to check |
| --- | --- |
| Basic connects on approach where Heavy misses. | Both reach 32 px. Basic can first hit on ticks 8–11. Heavy checks on 8. At walking speed the extra three ticks cover 7.5 px against a stationary target. |
| A second press seems ignored. | After a hit, pressing a skill on tick 23 and holding it produces no follow-up. A new press on 24 works. After a miss the boundary is 20/21. Basic repeats when held. READY describes a fresh input on the next tick. |
| The arm still looks busy when another attack can begin. | Left standing with no further input after a hit, Basic, Heavy and Palm retain their combat poses through ticks 28, 37 and 34 respectively. All can attack again on 24. New movement or an attack can replace the remaining pose. |
| A skill stops working after several seconds. | Starting at 80 MP against one stationary target with extra HP, pressing every 24 ticks, Heavy lands 12 times before the first unaffordable press at 4.8 s. Palm lands 17 times before 6.8 s. Check the MP prompt before blaming timing. |

The last row is a stress test. Ordinary hunts include movement, basic
attacks and pauses. With [one MP restored every 15 ticks](../../../internal/sim/mana_test.go),
long-run recovery is 4 MP/s while below cap. An 8 MP skill averages one
sustainable use per 2 s and a 6 MP skill one per 1.5 s if it is the only
spender. A five-minute test of repeated casts with unlimited MP answers a
different question from a five-minute hunt with normal resources.

## What the evidence changes

### Give success a signal players can learn

The first round cited [Kao's experiment with 3,018 players](https://www.sciencedirect.com/science/article/pii/S1875952118300879).
The middle settings did better than the extremes for playtime, but the
reported effect was small (partial η² = .006). The conditions changed
combat, enemy sounds, camera and even menu feedback together. A 50% slider
in our game has no direct correspondence to those settings.

[Kao and colleagues, CHI 2024](https://people.csail.mit.edu/dkao/pdf/3613904.3642656.pdf)
went further. In a preregistered action RPG experiment with 1,699 players,
some groups saw impact effects on every swing, others only on success.
Success-dependent feedback increased perceived competence by 0.45 points
on a seven-point scale in their model. The direct effect on voluntary
playtime was inconclusive. The authors suggest the large glow in one
condition obscured later hits and kills. They did not isolate occlusion
itself. Figures 2 and 5 are particularly useful for our sweep.

[Hicks and colleagues](https://lirias.kuleuven.be/server/api/core/bitstreams/d201f21c-ed67-4f9d-9c87-821b4addd1f1/content)
found improved visual appeal across two studies (40 and 32 participants)
without a corresponding objective performance improvement. A move can win
a preference comparison while leaving players equally unsure who was hit.
Ask those questions separately.

For ranged skills, [Seo and Kim's two 2D shooting experiments](https://journal.kci.go.kr/jksci/archive/articleView?artiId=ART001424911)
suggest a useful starting point. The journal abstract reports that
feedback on the exploding ships mattered more than feedback on the cannon.
That comparison concerns destruction. Test surviving enemies separately.
For a returning disc, hold the launch animation constant and change only
the target's reaction. Can players tell whether the return scored a second hit?

### Decide what moves through space

Three developer accounts suggest different solutions to a timing mismatch.

- [Thomas Vasseur on Dead Cells](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)
  describes testing the key poses before filling in motion. Try a readable
  pressure pulse with only preparation, release and dissipating energy.
- [Supergiant's High Speed update](https://www.supergiantgames.com/blog/hades-the-high-speed-update-patch-notes/)
  records changing an instantaneous blast to match its visible propagation.
  [Blizzard's combat VFX breakdown](https://news.blizzard.com/en-gb/article/23746639/diablo-iv-quarterly-updatedecember-2021)
  describes advancing the damage area with an expanding effect. These are
  precedents for changing mechanics when travel is part of the fantasy.
- [Kevin Leroy's projectile breakdown](https://80.lv/articles/constructing-vfx-worthy-of-league-of-legends)
  separates casting, travelling and contacting. Give a real projectile a
  recognisable leading edge. Tell the player if a lingering trail can still
  hurt an enemy. Check what happens when the caster turns around.

### Separate timing, commitment and physical effort

[Normoyle, Guerrero and Jörg](https://alinen.net/research/normoyle14DelayAndJitter.pdf)
found that varying delay impaired learning and affected judgements of
animation quality in a platform game. Their imposed delays differ from our
wind-up. The 133 ms until a possible hit is simulation time. Measuring
controller-to-screen latency requires observing the device and display.

[Eric Williams on cancelling](https://www.gamedeveloper.com/game-platforms/combat-canceled-i-god-of-war-i-action-game-design)
distinguishes remembering a command from executing it immediately.
[Supergiant's patch history](https://www.supergiantgames.com/blog/hades-updates/)
illustrates tuning individual transitions. If early presses cluster just
before recovery, first compare a clearer ready pose. A short buffer could
retain the attack's commitment but risk an unwanted second spend when
the player turns to leave. Changing the fresh-press rule needs owner review.

[Microsoft's input guidance](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
separates rapid presses, long holds and simultaneous buttons.
[Dead Cells' accessibility patch](https://deadcells.com/patchnotes/29)
also documents an unintended attack after teleporting with repeat enabled.
Test a retreat, menu close, map exit and modifier release before proposing
a repeat option. Count unwanted actions alongside missed ones.

### Use impact effects selectively

- **Pause and shake.** [Sugiyama and Inoue's 2026 study](https://www.jstage.jst.go.jp/article/digrajprocsummer/2026/0/2026_11/_article/-char/en)
  used [24 participants, ages 20–24, and guaranteed kicks in a 3D scene](https://www.jstage.jst.go.jp/article/digrajprocsummer/2026/0/2026_11/_pdf/-char/en#page=1).
  Paired comparisons favoured shake combined with a pause or slowdown at
  100–200 ms. That advantage vanished at 400 ms. They measured preference.
  A 100 ms global pause added to our 24-tick cycle would increase it to
  30 ticks and reduce the maximum hit cadence from 2.5 to 2 per second.
  Try holding a pose inside existing recovery first.
- **Camera.** [Lin and Tanaka's two experiments](https://doi.org/10.1098/rsos.251930)
  found that stronger shake could raise reported control and exhilaration
  during first-person attacks. The [full study](https://www.researchgate.net/publication/401890647_Influences_of_visual_effects_on_sense_of_agency_in_video_games)
  used discrete trials and subjective ratings. Neither result establishes
  whether a hunter can still see a landing or the next warning. Compare
  with a stable camera, keep shake optional and test the landing separately.
- **Controller.** [Waterloo's haptics study](https://uwaterloo.ca/haptic-experience-lab/projects/juicy-haptic-design-vibrotactile-embellishments-can-improve)
  compared six versions of a brick-breaking game with 38 participants.
  Vibration helped several experience ratings. Stronger embellishment offered
  little further advantage. Try a single optional pulse on a decisive hit.
  A multi-target sweep should remain understandable with vibration disabled.
- **Sound.** [Blizzard's sound team](https://news.blizzard.com/en-us/article/23731236/diablo-iv-quarterly-updateoctober-2021)
  varies repeated sounds and limits simultaneous voices. In the CHI study,
  random variation had no significant link to curiosity. Keep the sound
  that means “hit” recognisable while varying the texture around it.
  [Our field events](../../../cmd/game/field_events.go) already prioritise a
  Dewclaw defeat and a quieter surviving response. Listen on Reedbank.
  Orchard and Sluice use other creatures that do not play Dewclaw reactions.

## Carry this into new skill briefs

[Riot's account of designing a complex spell kit](https://www.leagueoflegends.com/en-us/news/dev/champion-insights-hwei/)
describes giving simple, repeated inputs useful outcomes while leaving
room for situational choices. [Blizzard's control retrospective](https://news.blizzard.com/en-us/article/23938062/directors-take-lifeweavers-growth-and-balance)
shows how a control scheme can lag behind a skill's changing role.
For ordinary hunting, make the first use useful and the next choice
interesting. Recheck the controls after each upgrade that changes that choice.

| Proposed move | Choice a player can practise | What must remain legible | Case to try |
| --- | --- | --- | --- |
| Rivet Lance | Step back for a tip hit or take a close hit now. | Mark the sweet spot on the weapon. Give the bonus a distinct target reaction only when earned. | Put a small and a large enemy at the same near edge. Can players predict the bonus? |
| Returning brass disc | Move after release to draw the return through a second target. | Show the live disc at reduced effects. Give launch, reversal, impact and catch different cues. | Turn or jump on the return. Can players predict whether the same target can be struck again? |
| Pressure guard | Spend the guard now or save it for the next dangerous hit. | Distinguish raising the guard, actually absorbing a blow and breaking under it. | Raise it into empty air, then against a real threat. Can players tell what was prevented without watching HP? |

## First playtest to run

1. **Check the current build first.** Use two matched runs on
   [Reedbank](../caelbridge-expedition/playtest.md#learn-and-bind-a-skill)
   with Palm Wave. Try a near hit, an edge miss and two targets with a
   bystander. Repeat standing, moving and jumping. Use a gamepad at normal
   speed with the HUD visible. Keep the annotated figure out of sight.
2. **Ask before explaining.** Have the player identify who took damage,
   who will chase, and what they saw or heard. Log false hits and overlooked
   hits separately against the trace. Ask how satisfying the blow felt
   afterwards. Record early presses, low MP and player damage separately.
3. **Isolate the cause.** Compare full and hidden personal effects with
   audio unchanged. Alternate which version people see first. Muting is
   a separate comparison. If mistakes cluster on moving misses and decrease
   without the wave, try the short pulse. If misses are already clear,
   keep the art and investigate the next most common complaint.
4. **Check the cost of the fix.** Repeat with a fresh group or new approach
   patterns. Keep the pulse only if false hits fall without more overlooked
   hits, obscured warnings or a loss of satisfaction. Recheck after five
   minutes of hunting and record whether players voluntarily keep using it.

These measurements predate the [playable comparison](../../../spikes/02-combat/README.md).
The initial hands-on feedback concerns overall feel. The overlap counts
come from simulated approaches. Player recognition and handheld latency
still need separate tests.

## Reproduce the measurements

From the repository root, run `go run docs/production/attack-study/measure.go`.
The [study program](measure.go) prints the two figure traces, the overlap
counts at 1, 10 and 20 pixels, the stationary pose timing and the first
rejected cast. It reads the current tuning and art. The figure contains
recorded frame indices from the stated revision. Recheck them if either
changes. For the input and animation boundaries run
`go test -count=1 ./internal/sim ./internal/travellerview`.
