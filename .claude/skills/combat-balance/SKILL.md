---
name: combat-balance
description: Evaluate or tune combat and game balance in Arcane Steampunk. Use for skill power, mana, cooldowns, encounter difficulty, job and build viability, hunting density, XP curves, loot, crafting and economy tradeoffs. For how a hit looks, sounds or feels, use combat-design.
---

# Combat and game balance

Start with the decision the player should face. What would make a hunter
save the wheel for escape, spend it on the crab or leave it unused?
Name an alternative worth keeping and a situation where it should win.
For a complaint, reproduce the moment before choosing a number to change.

## Pick the shortest useful check

- **Move, build or encounter.** Use the [combat checks](references/combat.md)
  for hit thresholds, real timing, resource pressure, combos, defence, job
  comparisons, farming routes and bosses. Use [combat-design](../combat-design/SKILL.md)
  for misleading feedback, input feel and readability.
- **Progression or economy.** Use the [game balance checks](references/progression.md)
  for XP, levels, point budgets, route choice, party rewards, loot tails,
  enhancements, crafting, prices and resource flows.
- **A disputed result or a broad review.** Use the
  [research and experiment guide](../../../docs/production/game-balance.md)
  for test design, interpreting evidence and the Machinist example. Follow
  effects across systems when they matter. Faster clears can change material
  supply, upgrade timing and the value of the next hunting ground.

Answer a narrow arithmetic question directly. For a tuning decision, work
through the following checks, scaling the investigation to the risk.

## Establish the baseline

1. Identify the build, mode, player level, gear, job, input and encounter.
   Recover missing context from the project. State consequential assumptions.
   Keep [full-game direction](../../../docs/studio-direction.md#combat-and-growth),
   [decided rules](../../../docs/design/README.md), running code, temporary
   studies and proposals distinct. Flag discrepancies that change the answer.
2. Protect the [explorer's choice](../../../docs/vision.md#first-playable).
   Check a credible retreat, a risky crossing and a stronger return. Ordinary
   hunting should be sustainable and relaxed. Elite and boss mechanics can
   demand more attention. Check what happens on both a short visit and a
   sustained run when judging progression.
3. Pick one primary outcome and the most important cost to watch. Specify
   units, denominator and what observation would change the recommendation.
   Use an existing target where one exists. Otherwise compare with a named
   baseline and label any suggested target as provisional.
4. For a new system, work back from a desired outcome such as surviving
   one mistake, landing a second hit before a warning ends or earning an
   upgrade in a short session. Calculate a feasible range, then test its
   edges against another build or route. Say when two goals conflict.

## Test the choice

Run the smallest comparison capable of disproving the diagnosis. For example,
change only spacing before raising area damage. Keep the same start, build,
time budget, command sequence and random seeds where possible. If the change
affects what is legal or useful next, also repeat with the same decision rule
that can adapt to each state. Label which comparison you ran.

- Check one step either side of the decisive HP, MP, timing or price threshold.
  Include a miss, failure or poor roll. Test interacting changes separately
  and together when the combination may be the cause.
- Split results by build and experience before combining them. If a result
  depends on one input rhythm or one route, test neighbouring timings or a
  second route. Show reversals and explain how you weighted each group.
- Compare a simple tactic with a practised one. Look for an easy strategy
  that wins across situations, repeated control, or a feedback loop that
  bypasses a cost. Include the price of performing the better tactic on a pad.
- Use current tuning and actual simulation where available. Separate
  calculated limits, recorded runs and player reports. Count resets,
  incomplete attempts and time spent waiting. Report the scope of any
  missing evidence. A scripted run can establish a mechanical result.
  Enjoyment, fatigue and clarity still need players.

## Make the call

For a tuning decision, lead with **keep**, **change**, or **test first** and
the reason. Show the smallest useful before/after comparison, who gains or
loses, and what stays fixed. For a proposed change name the field or rule,
value or range, expected effect and rollback signal. Give a reproducible
check or command plus one neutral question for the next playtest. When the
evidence supports keeping the current values, say so.

Keep an analysis in the conversation unless the owner requested an artifact.
When asked to implement, keep trials isolated, test the boundary and adjacent
systems, and report actual results. Changes to the vision or system design
documents go through [game direction](../game-direction/SKILL.md) with the owner.
