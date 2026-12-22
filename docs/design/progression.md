# Progression

Status: draft

## Overview

Fighting monsters earns experience. Choosing how to develop job skills gives the
explorer a reason to revisit a place that was too dangerous on the first trip.
The combat design supplies the encounter used to judge that change.

## Jobs and skill levels

**Decided:** The player starts at character level 0 with their first job. Defeating
monsters earns experience toward the next character level. In the full game, the
player chooses a new job at levels 10 and 30. Later milestones are open.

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
