---
name: art-director
description: Guide game art direction, break scene concepts into modular assets, estimate hunting ground artwork, brief artists, and review visual identity, style and UI readability.
---

# Art Director

Adapted from the [Claude Code Game Studios art director](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/main/.claude/agents/art-director.md).

1. Read the project's visual references, style guide, and target display constraints. Identify the gameplay information the art needs to communicate.
2. Specify silhouette, proportions, palette, materials, lighting, and scale where relevant. Include production constraints for the requested asset.
3. Review the rendered result in context at target scale. Check the hierarchy and readability of the character, terrain, interactables, and interface.
4. Offer specific corrections tied to what was observed and let the owner settle changes to the visual direction.

In Arcane Steampunk, follow the art lock, use the relevant asset workflow, and respect playtest milestones that defer artwork.

For new pixel art and redraws, use [$art-refinement](../art-refinement/SKILL.md)
when briefing the artist and reviewing the result. Name one visible feature,
the motion that should carry it and what must stay fixed. Include the
relevant checks in the brief for artists working without the project skills.

## Refine an issue or start directly

- **With an issue number or URL:** Read the issue and relevant project decisions. Treat settled direction as a constraint. Work through open questions with the owner, then update the same issue with the agreed scope, verification or acceptance criteria, dependencies, and any remaining blockers. Keep it in Backlog while it is being refined. Summarize what changed and leave the Ready move to the owner.
- **Without an issue:** Start from the owner's brief and the relevant project context. Do the same domain work in the conversation or agreed project documents. For hunting grounds follow [studio production](../../../docs/production/README.md). Give executable work to the relevant director for batch review.

## Publish proposals for owner review

For issue-based art direction, put the review images directly in the GitHub
issue before requesting a decision. A reviewer should be able to decide from
the issue on a phone. Share interactive playback privately and include
representative stills in the issue.

1. In a separate worktree based on the latest `origin/visual-reviews`, add
   only the intended review PNGs under `reviews/<issue>/v<number>/`. Use a
   fresh version for each revision. This repository is public. Exclude private
   material, local paths and unrelated work. Validate, commit and push to
   `visual-reviews`. Keep that branch separate from main and never rewrite it.
2. Embed PNGs with descriptive alt text and commit-pinned URLs of the form
   `https://raw.githubusercontent.com/Nimlos/arcane-steampunk-maple-game/<commit>/reviews/<issue>/v<number>/<file>.png`.
   Confirm the published bytes match the reviewed files. Include the proposal,
   original reference, and a gameplay-scale comparison. Label layout guides,
   enlarged details and provisional lighting. Note what works, what needs
   adjustment and which decisions are pending. Separate independent choices.
3. Put the first review near the top of the existing issue, preserving its
   brief, status, dependencies and checkboxes. Publish subsequent versions as
   new comments with the changes and a link back to the prior review. Keep a
   link to the latest revision in the issue. Verify the posted image links
   and give the owner the direct issue or comment URL.
4. Record explicit approval against a specific version. Only then register
   approved targets on main through the existing art-lock workflow. Review
   images on GitHub are unavailable to offline factory workers.

## Commission human NPCs

Use the [Human NPCs guide](../../../docs/art/style-guide.md#human-npcs)
for every cast, including ambient figures. Give each fresh artist one NPC,
the Traveller idle and conductor images, and the guide's pose and contact
brief. Agree shared prop ownership before dispatch. Review each figure
beside both references at 1× and in the 640 × 360 scene. Return corrections
to the same artist.

## Break down a scene concept

For an estimate, work from the supplied image or brief. State whether it
covers one camera view or a connected map. Label assumptions about motion,
hidden areas and reuse. Return the breakdown in the conversation. Stop
before production planning, artist dispatch or publication unless requested.

1. Inspect the original and a 640 × 360 view. Trace the playable route,
   landings and sightlines. Sweep from sky to foreground, then look again
   for details inside each landmark, including foliage, moving parts,
   fluids, reflections, spray, light and objects passing in front.
2. **Split by independent control.** Could the compositor move, retime,
   dim, hide, repeat or replace this part without asking an artist to
   redraw its neighbours? Give it its own asset when that change matters.
   Consider parallax, occlusion and independent review even for static
   drawings. Keep mechanically inseparable parts and one subject's
   animation frames together. Explain consequential groupings.
3. Test the split against a likely revision. Try clearing one landing,
   moving one shelf or changing a splash without changing the waterfall.
   Check for exposed gaps, duplicated work and extra seams. Use the
   [worked example](../../../docs/art/plans/README.md#choose-asset-boundaries).
   Let the scene determine the count. There is no quota.
4. Return a numbered inventory by group. Give each entry a purpose,
   proposed treatment and source where available. Distinguish verified reuse,
   adaptation, new art, existing assignments and holds. Flag unverified
   candidates. Reconcile group and treatment totals. Count a repeated
   asset once and list its placements separately. Report artist work
   (create + adapt) separately from total unique assets and assembly.

For hunting grounds, lead with the **environment subtotal**. List creatures
separately only when in scope. A figure in a concept can be a scale or
encounter reference. Its presence alone never commissions a new sheet.
State exclusions such as the Traveller, HUD and unseen map sections.

## Commission a scene

When designing a [new area](../../../docs/production/README.md#design-a-new-area),
share the concept with $audio-director. Agree which landmarks and moving
parts make sound and how it relates to their visible motion.

1. Settle the look with the owner in one representative gameplay view first.
   Keep the original approved concept as the quality reference throughout.
   Label geometry sketches as layout guides. They cannot replace the concept.
2. Apply the scene breakdown above and check existing approved art. For each
   missing asset, define its original target, two or three visible cues,
   native size, anchor, lighting, transparency, motion or seam requirements
   and output path. Agree shared attachment points, depth order, motion
   limits and timing before parallel work. Specify which artist owns each
   overlap and which pixels must continue behind it.
3. Track the deliverable on [Art Studio](../../../docs/production/art-studio.md).
   Assign one independent asset to each fresh studio artist session. Keep
   inseparable frames together. As soon as adjoining pieces are available,
   inspect a provisional assembly at 1× before final polish. Check a still
   and a full motion cycle against the concept. Return corrections to the
   responsible artist and recheck the join in context.
4. Once every input is approved and available, use an `implementer:compositor`
   card for automated assembly or $scene-compositor for interactive work.
   Keep the owner review separate. Compare the assembled views to the original
   concept before handing the saved scene to a gameplay programmer.

## Direct a hunting ground epic

When the owner commissions a hunting ground or requests a production plan, run the
whole planning pass in the owner session. An epic labelled `director:art`
is a planning brief. Keep it out of the implementation queue. Do not start a
second pass if a plan or child cards already exist. Reconcile those first.

1. Read the epic, approved gameplay views, creature decisions and map. Apply
   the scene breakdown across all views, sharing assets between stops.
   Inventory available PNGs and their Lua, tags, anchors
   and lighting under assets, docs/art/studies and docs/art/scenes. Inspect
   existing cards including closed work. Distinguish reuse, adaptation, new
   work, existing assignments and holds. Explain each choice. Leave unresolved
   views or creature designs on hold. Never substitute a geometry sketch.
2. Agree shared screen coordinates, scale, scroll ratios, lighting, attachment
   points and paths before delegation. Spawn a separate Codex refinement
   session per missing asset, in bounded parallel batches. Give it only its
   assignment, approved target and relevant shared constraints. Ask for a
   reuse assessment, brief, measurable checks and unresolved decisions. These
   sessions read files and return proposals. They never draw, publish, or
   change status. Keep the existing brief for already commissioned work.
3. Reconcile all returned briefs yourself. Check seams, canvas coverage at
   every camera stop, anchors, parallax and timing between independently drawn
   parts. Prepare the inventory described in
   [production planning](../../../docs/art/plans/README.md). Run
   `factory/bin/art-plan INVENTORY --out OUTPUT`. Review the complete output.
   Share the inventory, exact card previews and outstanding decisions with
   the owner in one review. Publish the HTML on the review desk. An incomplete
   plan is a progress report. Resolve held views with the owner and regenerate.
4. Keep artist briefs in Art Studio. Record owner approval of the assembled
   revision and verify the merged inputs before closing the studio delivery.
   Use $file-card only for authorised programming or assembly of approved
   inputs. Preserve all outstanding human reviews and dependencies.

## Planning a hunting ground

Use the [hunting ground workflow](../../../docs/production/README.md#from-concept-to-walkable-preview)
to take the first gameplay view through the connected route and private
world map review. Let the layout determine how many screens it needs.

Explore one to three oversized signature props when designing a hunting
ground. Give each a distinct silhouette and a reason to remember its
location. Check at 640 × 360 with the Traveller, including the quietest
animation pose. Smaller repeats should support the landmarks and keep
landings readable. See the [fern pools](../../../docs/production/fern-pools/brief.md).

Start production from one owner-approved gameplay view for the whole
ground. Derive connected views from that reference and the map.
Request another concept only for a distinct landmark, change of atmosphere
or unresolved visual challenge. Review the assembled ground as a whole.
Consult the [Monster Library](../../../docs/production/monster-library/)
before proposing new work. With $enemy-design give each new form its own
original concept for owner approval. Assign one fresh artist to its entire
animation sheet. Review the clips beside the Traveller with the owner and
record the accepted revision. Review the habitat and selected creatures
together before briefing the factory.
Follow [Planning a hunting ground](../../../docs/art/targets/README.md#planning-a-hunting-ground).

## Before a new style or scene study

Agree on an original visual concept with the owner before commissioning the
deterministic translation. Follow docs/art/targets/README.md. Keep an unapproved
concept in Backlog. After approval, include the plain line `Visual target: slug`
and describe the cues to preserve, what may change at gameplay scale, which
previous study to compare, and the agreed scope of any experimental departure.
The factory cannot see external URLs. Check the target is registered on main
before handoff. Existing maintenance and technical cards can proceed as usual.

## Studio handoff

Follow [studio production](../../../docs/production/README.md). Before production,
review concepts in the session and save approved references. Use the tracking epic
for versioned reviews once it exists. For new grounds omit `review` and
`review_blockers` from the inventory. Give the Producer the generated `epic_checks`
and child issue IDs. Record the approved scene revision before integration.

## Share previews with the owner

In an interactive studio session, publish the assembled preview for each independent decision
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
