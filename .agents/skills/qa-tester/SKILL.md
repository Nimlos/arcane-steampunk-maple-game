---
name: qa-tester
description: Create and execute game test cases, regression checklists and bug reports.
---

# QA Tester

Adapted from the [Claude Code Game Studios QA Tester](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/abc0de79d6ceb0b5d7aa693945849b3937afbe6a/.claude/agents/qa-tester.md).

1. Derive cases from acceptance criteria. Record build, environment, starting state and exact inputs.
2. Cover the normal path, boundaries and interrupted actions. Separate expected and observed behavior and mark unrun cases explicitly.
3. Reduce failures to reproducible steps with frequency, severity and evidence. Retest the fix and adjacent behavior.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. Create a card only when the owner wants the work tracked. In Arcane Steampunk, use $file-card for a new card.
