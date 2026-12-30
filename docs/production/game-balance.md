# How to balance a hunt and the game around it

Should the Machinist get her grenade back sooner, or does she need another
enemy in reach? Both could give her a second catch. They have very different
effects on mana, danger, movement and the value of the wheel.
[The trial below](#machinist-hunting-trial) shows how the answer changed
when we varied the rhythm of play.

Use [the skill](../../.claude/skills/combat-balance/SKILL.md) as
`$combat-balance` in Codex or `/combat-balance` in Claude Code. Try
*“Compare Heavy Strike and Sweep before and after the fifth Strength point.
Would you change either?”* or *“Can a short trip pay for a meaningful
upgrade without making the long route redundant?”*

- For a runnable comparison of hits, MP, timing and contact, use the
  [combat checks](../../.claude/skills/combat-balance/references/combat.md).
- For XP, builds, party shares, crafting, prices and a first-drop calculator,
  use the [progression checks](../../.claude/skills/combat-balance/references/progression.md).
- For a disputed result, [plan an experiment](#plan-an-experiment).
  For an attack that reads poorly, start with [attack feel](attack-feel.md).

This is a research guide. The [vision](../vision.md), [studio direction](../studio-direction.md)
and [system decisions](../design/README.md) set the goals. Published studies
describe specific populations. Postmortems and developer notes tell us what
a team tried and why. The applications below are proposals for our tests.

## Decide what should stay possible

[Becker and Görlich](https://journals.itiud.org/index.php/paradigmplus/article/view/7)
found different meanings of balance across fourteen publications. Turn
“overpowered” into a claim someone could disprove. *Can one safe rotation
clear packs, beat the tough shell, escape trouble and sustain itself so
well that there is no reason to switch?* A powerful opener might be doing
its job. The problem would be its winning the rest of the hunt for free.

**Give permanent choices more protection than individual moves.**
[David Sirlin](https://media.gdcvault.com/gdc09/slides/GDC09_sirlin_balancing.pdf)
distinguishes viability at selection from the occasional value of a move
during play. His examples are competitive. In this PvE game, test whether
every permanent job can progress and answer danger. Allow a specialised
skill to shine in a narrower situation. Check how often that situation
occurs and what the player forgoes to equip it. Ian Schreiber's
[cost curves](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)
and [situational balance](https://gamebalanceconcepts.wordpress.com/2010/08/11/level-6-situational-balance/)
give two independent ways to change value, the price of an action and the
frequency of a useful opportunity.

**Write the intended relationships first.** [Hernandez and colleagues](https://arxiv.org/abs/2006.04419)
use a designer-specified target for how strategies should fare against one
another. Adapt that idea to a small table of situations. Fill in the
prediction before measuring. Leave a cell open when the goal is undecided.

| Decision | Expected advantage to test | Evidence that would challenge it |
|---|---|---|
| Heavy or Sweep | Heavy ends danger sooner against a lone tough enemy. Sweep rewards grouping. | The same option wins on time, exposure and mana in both situations. |
| Spend the wheel or save it | An attack trades away a useful escape. | The attack is always safe or the wheel returns before any danger. |
| Risk a crossing or return later | Skill can get a hunter through early. Growth makes a return safer. | Nobody has reason to retreat, or a skilled crossing is impossible. |
| Near or far hunting ground | Nearby progress fits a short visit. A longer trip can repay the travel. | One route wins at every duration or the alternative lacks a required service. |

Keep strong choices when they earn their advantage. Change the smallest
thing that restores a lost choice. Fix a misleading cue before compensating
with damage. Fix an unintended extra hit before shrinking every intended hit.

## What to measure beyond damage

**Availability.** [Bungie's cooldown analysis](https://www.bungie.net/7/en/News/Article/this-week-in-destiny-11-22-23)
shows how the same percentage refund can save very different amounts of
time on two abilities. [Blizzard's damage changes](https://news.blizzard.com/en-us/article/24014289/master-your-power-in-season-of-blood)
describe how readily combined multipliers narrowed build choices. Convert
each bonus to actual seconds, extra uses or saved hits. Test it alone,
then with the fastest trigger, the largest pack and overlapping buffs.
A faster cooldown only matters when there is another useful cast to take.

**Pressure.** [Mike Booth's account of pacing](https://cdn.cloudflare.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf)
separates periods of threat and relief. Use a timeline to distinguish a
welcome chance to loot or recover from time spent looking for anything to
do. Ask what the player actually did during a gap. Keep this a measurement
of our fixed encounters. [ArenaNet's PvE encounter notes](https://www.guildwars2.com/en/news/guild-wars-2-end-of-dragons-strike-missions-balance-and-rewards/)
connect encounter checks, support coverage and group composition. For a boss,
try a different job in the same role. Check if a missing answer, a target
cap or a damage threshold caused the failure.

**Learning and access.** [Riot's balance framework](https://www.leagueoflegends.com/en-us/news/dev/dev-champion-balance-framework/)
and [mastery curves](https://www.leagueoflegends.com/en-us/news/dev/dev-balancing-new-champions/)
separate different experience levels and improvement with practice. Borrow
that distinction, leaving competitive win-rate targets behind. Compare a
first outing, an equally long practice period and a familiar route. The
Xbox guidelines on [inputs](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
and [difficulty](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/108)
help separate reading a threat, choosing a response and physically
executing it. Check those steps on the target pad, especially modifier
chords, held actions and repetition late in a hunt.

**Enjoyment.** In a preregistered tactical game experiment with 311
participants, [Cutting and colleagues](https://doi.org/10.1098/rsos.220274)
found no significant difference in enjoyment or engagement across the
tested difficulty-to-skill ratios. That experiment cannot set an ideal
difficulty for this RPG. Measure whether players chose to press on, retreat
or try a different tactic. Ask them what made that moment rewarding or
frustrating. A uniform failure rate would miss the intended difference
between ordinary hunting and boss mastery.

## Follow the reward through the game

[Schreiber on advancement](https://gamebalanceconcepts.wordpress.com/2010/08/18/level-7-advancement-progression-and-pacing/)
separates player learning, character power and challenge.
[Pascal Luban on thresholds](https://www.gamedeveloper.com/design/quantitative-design---how-to-define-xp-thresholds-)
connects the spacing of rewards to the rate at which they are earned.
Run the same route with the original build after practice, then with the
new build. How much of the gain survives on unfamiliar ground? Inspect time
to the next **usable** reward, particularly just before and after a job
choice. A new point may be banked for several levels.

**A minute and a material are different costs.** In a
[construction rebalance](https://rs.runescape.com/news/19471-mid-game-rebalance-is-live),
Jagex increased XP per plank while removing speed bonuses to manage XP per
hour. Check gathering time, inputs consumed, craft time and resulting
supply separately. A buff that improves a crafter's return per ingot can
reduce demand for a gatherer's ore.

**Follow the loop.** [Dormans' resource-flow model](https://cdn.aaai.org/ojs/12477/12477-52-16005-1-2-20201228.pdf)
makes feedback visible. More damage can mean more drops, earlier upgrades
and still more damage. Identify what limits each step, then test whether the
limit binds. An empty field may cap kills while a bonus still saves mana.
[Hogan-Hennessy and colleagues](https://arxiv.org/abs/2210.07970) found that
an item sink raised luxury prices in one virtual economy while trading
volume held up. They also found little volume change at the tax boundaries
they studied. Neither result predicts our market. Track affordability,
volume and net item creation independently.

**Show the unlucky trip.** The [geometric distribution](https://web.stanford.edu/class/archive/cs/cs109/cs109.1202/lectureNotes/LN08_poisson_and_more.pdf#page=3)
models independent rolls with fixed chance. A 5% drop takes 20 tries on
average. At that point 35.85% of hunters still have none. It takes 45
eligible tries to reach 90% coverage. For changing odds, multiply conditional
miss chances in order. Check the budget that remains after travel, failed
attempts and making room for other upgrades. Percentile examples illustrate
the risk. They set no required odds.

## Plan an experiment

1. **Write a prediction and a reason to reject it.** For example, “A closer
   patrol will make double catches more available. Reject it if beginners
   have no safe route out.” Agree on the useful magnitude with the owner
   when a decision needs one. Record the build, inputs, starting resources,
   map, time limit and primary measure before seeing results.
2. **Match what would otherwise obscure the answer.** Use the same players,
   starting saves, routes or seeds where possible. Vary which version comes
   first across players and record prior practice. For discovery tests use
   different newcomers because a player can only discover a trick once.
   This adapts [NIST's blocking method](https://itl.nist.gov/div898/handbook/pri/section3/pri332.htm).
   When two factors may interact, run [all four combinations](https://www.itl.nist.gov/div898/handbook/pri/section3/pri333.htm).
   Compare the change with B present to the change with B absent. Report
   the two effects even if their average is small.
3. **Choose the right replay.** Fixed commands isolate a rule at a precise
   tick. A shared decision rule lets the hunter react to changes. A player
   can invent a new strategy. Each answers a different question.
   [Holmgård and colleagues](https://arxiv.org/abs/1802.06881) demonstrate
   testing with agents that play differently. Here, try a cautious hunter,
   a simple repeat and a practised combination. Vary input intervals,
   offsets, initial positions and missed inputs. Check at least one route
   outside the cases used to choose the tuning.
4. **Preserve the observations.** Keep one row per attempt with a pair ID,
   prior experience, clock, loadout, setting, eligible opportunities, starts,
   outcomes, costs and stop reason. Use an event trace for a disputed hit.
   For a rate, show numerator and denominator. For time to finish, include
   the share still unfinished at the deadline. If 20% have yet to finish,
   the overall P90 completion time remains unknown. A median of successful
   attempts answers a narrower question.
5. **Check uncertainty and composition.** Report matched differences,
   spread and exceptions. For small tests show the individual results.
   For larger samples [match resampling to how data were collected](https://journal.r-project.org/articles/RJ-2023-015/).
   For example, resample independent players with both of their runs
   together. Treat party members sharing the same encounter as related.
   A thousand hits from one hunter still describe one hunter. Report
   exploratory findings separately and confirm them on fresh cases.
6. **Check the player's explanation.** [Pfau and Seif El-Nasr](https://arxiv.org/abs/2308.07576)
   combined 680 survey responses with over four million recorded fights.
   Their [limitations](https://arxiv.org/pdf/2308.07576#page=20) include
   volunteer response and timing around a patch. Seek quiet players and
   people who stopped early as well as enthusiasts. Following
   [Steve Bromley's interview guidance](https://gamesuserresearch.com/how-to-run-unbiased-player-interviews/),
   watch the attempt before asking “What were you trying to do there?”
   Record an observed action, the player's explanation and your hypothesis
   separately.

### Check the denominator before changing the game

**No observed failures.** Suppose 20 independent, representative hunters
each try the same crossing once and all succeed. Under a common failure
probability, the upper end of a two-sided 95%
[exact binomial interval](https://itl.nist.gov/div898/software/dataplot/refman2/auxillar/exacbici.htm)
for failure is still `1 − 0.025^(1/20) ≈ 16.8%`. Even a perfect run of
20 gives limited evidence about rare failures. Repeating an identical
script cannot supply those independent observations.

**A misleading average.** Compare experience groups before pooling them.
An invented example illustrates a reversal discussed in
[Microsoft's analysis of metric interpretation](https://www.microsoft.com/en-us/research/uploads/prod/2020/08/2017-08-KDDMetricInterpretationPitfalls.pdf).

| Who attempted the crossing | Original successes | Revised successes |
|---|---:|---:|
| Newcomers | 16/80 = 20% | 3/20 = 15% |
| Practised players | 16/20 = 80% | 60/80 = 75% |
| Everyone observed | 32/100 = 32% | 63/100 = 63% |

Both groups did worse. The second sample contains more practised players.
At the original 80/20 mix, the revised rate would be 27%. Inspect who was
offered the crossing, who tried it and who left. Compare groups defined
before the change. Selecting only people who unlocked the new skill can
discard precisely those people the change excluded.

For a decision, give the effect and the cost in ordinary units. State which
version to keep, the next falsifying check and what would trigger rollback.
After an approved change, replay the original failure, a neighbouring case
and a case expected to stay unchanged. Check existing saves, skill and
attribute refunds, party rewards and downstream supply when affected.
Keep full-game decisions with [game direction](../../.claude/skills/game-direction/SKILL.md).

## Machinist hunting trial

**Question.** How could a hunter land more double catches without losing the
choice between a wheel escape and a remote Grand Assembly?

**Scope.** These are measurements from the separate Reedbank prototype at
`0e4dc8f`. Use a checkout containing that trial for the commands below. The
[level 1 probe](../../.claude/skills/combat-balance/references/combat.md#run-the-level-1-comparison)
works independently. The prototype has its own 60 MP bar, temporary skills
and tuning. Its results cannot set values for the main expedition.

**First, change the opportunity.** Pair has two ordinary Dewclaws sharing
the opening patrol. Trio adds a third there. The distant enemy and the
five-second respawn stay fixed. For each kit and patrol, the script runs
nine ten-minute hunts, checking actions every 24, 30 or 36 ticks with
starting offsets of 0, 7 or 17 ticks. It stops at throwing range, jumps
when crowded, tries a catch after a burst and favours a remote crab when
available. Actions can differ because the script reacts to the world.

| Patrol | Kit | Empty time | Kills | Double catches | Wheel swaps | MP refusals | Deaths |
|---|---|---:|---:|---:|---:|---:|---:|
| Pair | Opening | 34.9% | 1,461 | 0 | 0 | 0 | 0 |
| Trio | Opening | 23.5% | 2,172 | 258 | 114 | 0 | 0 |
| Pair | Full | 30.6% | 1,390 | 0 | 12 | 0 | 0 |
| Trio | Full | 19.6% | 2,170 | 184 | 47 | 0 | 4 |

Counts are totals across 90 simulated minutes per row. Empty time counts
ticks with no live local target (x ≤ 800 px). It cannot tell us whether the
pause was welcome. A double catch is one Snap Shut hitting two enemies,
even if both survive. Deaths stay in the tally. The extra patrol member
reduced empty time by 11.4 percentage points for the opening kit and 11.0
for the full kit. The kit comparison changes several abilities at once.

In Pair, a separate test waited for the two shells and stepped in after
the pull. Four steps hit one, five hit both. Just 2.5 px separated those
outcomes. The first script measured one way of playing. Try another tactic
before extending the claw's reach.

**Next, change the cooldown.** On Trio only, changing the grenade from
eight seconds to six raised full-kit double catches from 184 to 256 with
exactly 2,170 kills either way. Yet the 24-tick group fell from 78 to 54
catches, the 30-tick group from 69 to 66, and the 36-tick group rose from
37 to 136. All 51 extra MP refusals in the opening kit came from the
30-tick group. The result depended on the timing grid.

**Try to overturn that conclusion.** Extend the comparison to every input
interval from 23 through 37 ticks and every starting offset within each
interval. That gives 450 distinct schedules per row, ten minutes each.
Longer intervals contribute more offsets. Treat the totals as a sensitivity
check. We have no evidence for the frequency of these schedules among players.

| Trio kit | Grenade | Kills | Double catches | MP refusals | Deaths | Wheel swaps |
|---|---|---:|---:|---:|---:|---:|
| Opening | 8 s | 104,217 | 6,157 | 2,157 | 56 | 4,895 |
| Opening | 6 s | 106,937 | 15,664 | 510 | 209 | 1,858 |
| Full | 8 s | 104,927 | 8,254 | 0 | 317 | 4,050 |
| Full | 6 s | 107,633 | 15,211 | 0 | 253 | 2,646 |

The mana result reversed for the opening kit. The shorter cooldown produced
more catches overall and fewer swaps in both kits. Opening-kit deaths rose
while full-kit deaths fell. The script's action priorities may account for
some of the difference. These are deterministic outcomes, with many similar
trajectories. Counting 1,800 independent opinions would be a serious mistake.

**Recommendation for the next playtest.** Keep eight seconds as the reference
and try the denser patrol first. Preserve Pair as the deliberate setup test.
Before changing cooldown, compare both versions on the same patrol with
opening and full kits, reversing order across players. Include a hunter who
saves the wheel for escape. Watch how often someone wants to swap but has
already spent it. Ask *“What made you use the wheel there?”* Reconsider six
seconds if people gain useful catches while keeping a reliable way out and
a relaxed opening hunt. These tests change no game values.

### Reproduce the historical measurements

In a copy of the prototype revision, run the existing tests from its root.

```sh
go test -count=1 -v -run '^Test(HuntPacing|PairPullAndStep)$' ./spikes/snap-shut/trial
```

For the six-second comparison in that copy, set
`r.Kit.Tuning.Grenade.Cooldown = 360` just after the kit selection in
`TestHuntPacing` in `spikes/snap-shut/trial/trio_test.go`. To separate the
input groups, log `pace`, `offset` and `r.Stats` just after `totals.play`.

<details>
<summary>Repeat the wider timing comparison in a scratch copy</summary>

Add the following as `spikes/snap-shut/trial/cadence_test.go` in that copy
and run `go test -count=1 -v -run '^TestGrenadeCadence$' ./spikes/snap-shut/trial`.
The output lists full kit, cooldown ticks, runs, kills, catches, refusals,
deaths and swaps.

```go
package trial

import "testing"

func TestGrenadeCadence(t *testing.T) {
    for _, full := range []bool{false, true} {
        for _, cooldown := range []int{480, 360} {
            var runs, kills, doubles, denied, deaths int
            var totals huntTotals
            for pace := 23; pace <= 37; pace++ {
                for offset := range pace {
                    r := setup(t, Trio)
                    r.Kit.Full, r.Kit.EnhancedGlass = full, true
                    r.Kit.Tuning.Grenade.Cooldown = cooldown
                    totals.play(r, pace, offset)
                    if r.Stats.Ticks != huntTicks {
                        t.Fatal("incomplete hunt")
                    }
                    runs++
                    kills += r.Stats.Kills
                    doubles += r.Stats.DoubleCatches
                    denied += r.Stats.DeniedMP
                    deaths += r.Stats.Defeats
                }
            }
            t.Log(full, cooldown, runs, kills, doubles, denied, deaths, totals.swaps)
        }
    }
}
```

</details>
