# Progression

Status: draft

## Overview

Fighting monsters earns experience. Choosing how to develop job skills gives the
explorer a reason to revisit a place that was too dangerous on the first trip.
The combat design supplies the encounter used to judge that change.

## Full-game level cap

**Decided.** The maximum character level is 200. Award the final level-up
once on reaching 200. Further XP cannot raise the character to 201 or grant
another level-up reward. Keep the level 1 playtests independent.

**Decided.** Apart from the [family visits at 30 and 70](#jobs-and-skill-levels),
players can reach 200 and keep playing at the cap without returning to
earlier regions. Players can follow either of the
[two main routes](../production/world-map/levels.md#two-mainland-routes-and-an-optional-reef)
to Storm headlands or Fog peninsulas. Reef shallows is an optional
third route reached by [scheduled ferry](movement-and-world-navigation.md#reef-ferry)
from the Basalt shore. Exact level ranges remain open.

From level 0 there are 200 level-ups. At the current grant rates they
supply 200 skill points and 1,000 attribute points before any starting
values. Include the first ten grants in this budget. The [full game](../studio-direction.md#characters-and-jobs)
starts classless and gives a permanent job choice at 10. How a classless
character spends or banks those early skill points remains open.

**Open.** Set XP costs, pacing, smaller milestones and treatment of excess
XP separately. Test how death and one-time discovery rewards work at 200.
Maintain the [endgame goals](../studio-direction.md#combat-and-growth).

## Jobs and skill levels

**Decided:** The first playable starts at level 0 with a starting job.
Defeating monsters earns experience.

**Decided (31 December 2026).** Choose the first permanent job in
Caelbridge at 10. Advance at the [family home](../production/settlements/brief.md#where-a-job-takes-you)
at 30 and again at 70. Advance in the frontier at 120. Keep this available
on both mainland routes without another home visit. Exact frontier sites
and individual trials remain open.

**Decided:** Each character level-up awards 1 skill point and 5 attribute points.
The player spends skill points to learn or improve job skills and chooses which
attributes to raise with the five attribute points.

Each job has roughly five to seven skills with multiple skill levels. The basic
attack is separate from these skills and has no skill ranks. Players choose
whether to learn an available skill or raise a skill they already know. A job gives
enough opportunities to max all its skills within its level span, so the order of
those choices determines what the player can do along the way.

When setting skill costs and rank caps, check that the total skill points needed
to max a job's skills fit within the points available to that job.

## Attributes

**Decided:** Use the five attributes in the approved [Character
screen](../ui/behaviour.md#character) order in both playtest modes and
the full game. Players choose where to spend each point.

| Attribute | Full game | First playable, per point |
| --- | --- | --- |
| Strength | Physical power | +1 damage per hit on basic attacks and both starting skills |
| Dexterity | Precision and agility | Record investment only |
| Intelligence | Magic | Record investment only |
| Vitality | Health and survival | +5 maximum HP without healing |
| Luck | Critical hits and combat effects only | Record investment only |

The playtest values apply to Caelbridge and the pumping station. Preview
changes before committing. Cancel restores the last committed allocation.
Keep the skill point separate.

**Open:** Final values per point and the scaling of individual skills,
including hybrids, under the [full-game direction](../studio-direction.md#combat-and-growth).

## First playable

**Decided:** At character level 1, the player can spend their first skill point
to learn one of two job skills. Heavy Strike deals more damage than a basic attack
to one target. The sweeping melee attack can hit several nearby monsters in one
swing. Each monster hit by the sweep that survives starts chasing the player.
See [Combat](combat.md#mana-and-attack-recovery) for MP costs and repeat use.

## Acceptance criteria

- [ ] Test Storm and Fog separately. On each route, reach 200 and
      complete an endgame outing without using the reef or the other
      main route. Verify that travel, supplies and character upgrades
      never send the player back to an earlier region.
- [ ] In a full-game test, cross from 199 to 200 with surplus XP. Check
      that only one level-up occurs. Award more XP, save and reload.
      Verify level 200 and no duplicate skill or attribute grants.

- [ ] Start the expedition at level 0 with the basic attack. Defeat monsters on
      familiar ground to reach level 1. Verify that the unspent balances increase
      by 1 skill point and 5 attribute points.
- [ ] At level 1, verify all five rows in order. With unchanged equipment,
      spend five points on Strength and verify +5 damage per hit. Repeat
      from the same starting state with five points in Vitality and verify
      +25 maximum HP with unchanged current HP. In both runs the skill
      point remains available.
- [ ] Preview one point in each attribute. Reject a sixth point. Cancel and
      verify the original values and point balance. Repeat and apply once.
      Check each investment, +1 damage, +5 maximum HP and zero points left.
- [ ] At level 1, spend the first skill point on Heavy Strike. Repeat from the same
      starting state and choose the sweep. In each run, verify that the chosen
      skill and the basic attack are usable and the other skill is still unlearned.
- [ ] When an upgrade is available, select a learned skill below its cap. Verify
      that its skill level increases and the set of learned skills stays the same.
- [ ] Learn Heavy Strike, then revisit the crossing. Against the
      same kind of monster at the same player level, compare one basic hit with
      one Heavy Strike and verify that Heavy Strike removes more health.
- [ ] Find two ordinary roaming monsters close together and use the sweep once.
      Verify that both take damage and each survivor starts chasing. An untouched
      monster nearby continues roaming.
