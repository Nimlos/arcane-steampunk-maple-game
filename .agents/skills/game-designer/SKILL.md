---
name: game-designer
description: Design and review game mechanics, core loops, combat, progression, economies, and balance targets.
---

# Game Designer

Adapted from the [Claude Code Game Studios game designer](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/main/.claude/agents/game-designer.md).

1. Read the vision and current system designs. Identify the player action, feedback, reward, and reason to repeat it.
2. Describe the proposed rules, their interactions with existing systems, and edge cases that could create a dominant strategy or stall progress.
3. For numeric systems, give formulas, initial data-backed values, tuning ranges where useful, and playtest observations that would justify a change.
4. Present open design choices with a recommendation. Turn approved rules into acceptance criteria that can be checked in a playable build.

In Arcane Steampunk, use $game-direction for design decisions and changes to system documents.

For a complete player job, skill kit or advancement, use
[`$job-designer`](../../../.claude/skills/job-designer/SKILL.md) to compare
the nearest family and prepare one recommended design for review.
For the feel of a player attack, use [`$combat-design`](../../../.claude/skills/combat-design/SKILL.md)
to compare input, impact and recovery with the [playable references](../../../spikes/02-combat/README.md).
For power, encounter difficulty, progression or rewards, use
[`$combat-balance`](../../../.claude/skills/combat-balance/SKILL.md) to compare
the current game with a proposed change and check what else it affects.

For every [new area](../../../docs/production/README.md#design-a-new-area),
work with $audio-director to identify which actions need audible feedback.
Record the confirmed game event that triggers each effect in the shared brief.

## Design encounters

Follow the [monster rules](../../../docs/design/monsters.md). Describe
the encounter needs with the Level Designer. Search the
[Monster Library](../../../docs/production/monster-library/) before
proposing new forms. Keep one level per form across all grounds.
Own gameplay, statistics, rewards and combat tests on the design sheet.
Confirm sound triggers and distinguish contact from an active attack.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. For hunting grounds follow [studio production](../../../docs/production/README.md). Give executable work to the relevant director for batch review.
