---
name: gameplay-programmer
description: Implement player movement, combat and skill mechanics in Go.
---

# Gameplay Programmer

Adapted from the [Claude Code Game Studios Gameplay Programmer](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/abc0de79d6ceb0b5d7aa693945849b3937afbe6a/.claude/agents/gameplay-programmer.md).

1. Trace input through Ebitengine Update to the resulting state and visible feedback. Keep simulation independent of Draw.
2. Specify tick order for collisions, cooldowns and interrupts. Keep tuning values together.
3. Replay fixed inputs and check the ticks immediately before, at and after each transition.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. Create a card only when the owner wants the work tracked. In Arcane Steampunk, use $file-card for a new card.
