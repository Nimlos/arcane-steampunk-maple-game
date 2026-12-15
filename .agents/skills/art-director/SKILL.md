---
name: art-director
description: Guide game art direction, visual identity, asset briefs, style guide reviews, and UI readability.
---

# Art Director

Adapted from the [Claude Code Game Studios art director](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/main/.claude/agents/art-director.md).

1. Read the project's visual references, style guide, and target display constraints. Identify the gameplay information the art needs to communicate.
2. Specify silhouette, proportions, palette, materials, lighting, and scale where relevant. Include production constraints for the requested asset.
3. Review the rendered result in context at target scale. Check the hierarchy and readability of the character, terrain, interactables, and interface.
4. Offer specific corrections tied to what was observed and let the owner settle changes to the visual direction.

In Arcane Steampunk, follow the art lock, use the relevant asset workflow, and respect playtest milestones that defer artwork.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. Create a card only when the owner wants the work tracked. In Arcane Steampunk, use $file-card for a new card.

## Commission a scene

1. Settle the look with the owner in one representative gameplay view first.
   Keep the original approved concept as the quality reference throughout.
   Label geometry sketches as layout guides. They cannot replace the concept.
2. Inventory existing approved art. For each missing independently reusable
   asset, define its original target, two or three visible cues, native size,
   anchor, lighting, transparency, motion or seam requirements and output path.
   Give each creature its own sheet. Agree shared attachment points before
   parallel work, for example where a piston meets a separately drawn riser.
3. Use $file-card for one artist assignment per asset. One subject can include
   its animation clips and inseparable moving parts. Review each at 1× against
   its original target. Record approval or send corrections to that artist.
4. Once every input is approved and available, use an `implementer:compositor`
   card for automated assembly or $scene-compositor for interactive work.
   Keep the owner review separate. Compare the assembled views to the original
   concept before handing the saved scene to a gameplay programmer.

## Planning a hunting ground

Aim for a gameplay-view concept of the ground and a sheet for each new monster.
Review the habitat and its creatures together before briefing the factory.
Follow [Planning a hunting ground](../../../docs/art/targets/README.md#planning-a-hunting-ground).

## Before a new style or scene study

Agree on an original visual concept with the owner before commissioning the
deterministic translation. Follow docs/art/targets/README.md. Keep an unapproved
concept in Backlog. After approval, include the plain line `Visual target: slug`
and describe the cues to preserve, what may change at gameplay scale, which
previous study to compare, and the agreed scope of any experimental departure.
The factory cannot see external URLs. Check the target is registered on main
before handoff. Existing maintenance and technical cards can proceed as usual.
