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
The player spends skill points to learn or improve job skills and distributes
attribute points among attributes to raise the character's base damage.

Each job has roughly five to seven skills with multiple skill levels. Players choose
whether to learn an available skill or raise a skill they already know. A job gives
enough opportunities to max all its skills within its level span, so the order of
those choices determines what the player can do along the way.

When setting skill costs and rank caps, check that the total skill points needed
to max a job's skills fit within the points available to that job.

**Open:** Which attributes contribute to base damage, and how does the job affect
that calculation?

## First playable

**Decided:** At character level 1, the player can choose to learn Heavy Strike, a
single-target melee hit that deals more damage than the basic attack. The familiar
crossing gives the player a place to try it against a monster they fought before.

**Open:** What other skill choice does the expedition offer at level 1?

## Acceptance criteria

- [ ] Start the expedition at level 0 with the basic attack. Defeat monsters on
      familiar ground to reach level 1. Verify that the unspent balances increase
      by 1 skill point and 5 attribute points.
- [ ] Record base damage before distributing the attribute points. Allocate the
      five points and verify that base damage increases and the skill point is
      still available.
- [ ] Reach character level 1. Verify that Heavy Strike is available to select
      and becomes usable when the player chooses it.
- [ ] When an upgrade is available, select a learned skill below its cap. Verify
      that its skill level increases and the set of learned skills stays the same.
- [ ] Learn Heavy Strike, then revisit the crossing. Against the
      same kind of monster at the same player level, compare one basic hit with
      one Heavy Strike and verify that Heavy Strike removes more health.
