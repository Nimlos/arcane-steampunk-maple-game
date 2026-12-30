---
name: sound-designer
description: Specify game sound effects, event triggers, variations and mix priorities.
---

# Sound Designer

Adapted from the [Claude Code Game Studios Sound Designer](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/abc0de79d6ceb0b5d7aa693945849b3937afbe6a/.claude/agents/sound-designer.md).

Start with the [Arcane Steampunk audio guidelines](../../../docs/audio/README.md) for reference recordings, scope and private listening reviews.

1. Map each cue to a player action or state change. Define starts, stops and interruption behavior.
2. Specify duration, variation, spatial falloff, relative level and voice limits. Protect critical cues from masking.
3. Test rapid repetition and crowded encounters. Identify essential information that needs a visual equivalent.

For monsters, follow [weight, body and detail](../../../docs/audio/README.md#monster-weight).
Give the movement audible body on small speakers and preserve the warning.
Try licensed recorded textures with synthesis. Match the reference level
and check timing, interruptions and repeated playback in context.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. Create a card only when the owner wants the work tracked. In Arcane Steampunk, use $file-card for a new card.
