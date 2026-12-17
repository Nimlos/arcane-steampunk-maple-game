# From studio brief to playable hunting ground

Start with `$creative-director create a hunting ground`. Keep the conversation
and its open questions off the project board. Save the handoff in
`docs/production/<slug>/brief.md`. A lead can resume from that path in a fresh
session. Link existing decisions and approved references. Use the existing
game and art direction workflows for changes to system documents or the art lock.

## Art Studio

Use [Art Studio](art-studio.md) for visual work. One human-owned delivery
blocks its programming consumers until the accepted sources reach main.

## Studio brief

| Lead | What the next person needs |
| --- | --- |
| Creative Director | Player experience, concept, landmarks, creature sheets, approved decisions and open questions |
| Game Designer | Encounter loop, contact and attack rules, damage, HP, rewards, respawn and playtest expectations |
| Level Designer | Scaled map, traversal limits, camera stops, patrol bounds, spawn points, safe areas and exits |
| Art Director | Registered references, anchors, animation clips, placement and the [art inventory](../art/plans/README.md) |
| Technical Director | Existing systems to reuse, new code or data, dependencies, verification and integration order |
| Producer | Current milestone, tracking epic, linked assignments, outstanding decisions and evidence |

The owner decides when to commission the ground. At that point the Producer
reuses or creates one tracking issue with the owner's authorization. Keep it
outside the factory queue, without an implementer label. Reuse an existing
parent if the ground is already tracked. Do not move an epic to Ready.
Work on art and gameplay can proceed independently as their inputs settle.

## Prepare the batches

1. The Art Director runs `factory/bin/art-plan` with the commissioned epic.
   Review the generated artist and compositor proposals together. Put
   `epic_checks` on the epic. Keep art assignments on the studio board.
2. Ask `$technical-director plan <slug>` to prepare
   `docs/production/<slug>/plan.json`. Copy the structure of
   [the fictional example](example.json). Run this offline example to see
   a proposed route, a design question and a withheld integration.

   ```sh
   factory/bin/ground-plan docs/production/example.json
   ```

   Use a positive epic number. Each decision is null until explicitly accepted,
   then a short evidence reference such as an owner comment and approved revision.
   Clear affected decisions when the underlying work changes. The preview
   trusts these references. It cannot grant approval or verify the evidence.

   List work in prerequisite order using unique keys. Include the issue number
   for existing work, including art and assembly. For new coder work use
   `gameplay` for independent simulation, map or data work and `integration`
   for anything relying on the final scene. Supply `after` as a list of earlier
   keys. Use `question` to hold an unresolved task and all its dependents.
   Replace it with a summary, design link or brief, checks and exclusions once
   resolved. Use an optional `decisions` list for the decisions section of $file-card.
3. Present the exact proposed titles, bodies and blockers. Keep each PR small
   enough for one worker to verify. File only the owner's approved proposals
   with $file-card. Resolve local keys to real GitHub dependencies, record the
   resulting issue numbers in the plan and rerun the preview. Never file
   example data, studio holds, manual checks or an existing issue again.
   Filing and moving to Ready are separate owner decisions.

## Track and accept

Use `$producer ground <slug>` during a briefing. Refresh from the current plan,
art inventory and live children. Maintain the checklist above the coder previews
in a clearly marked section of the epic. Use GitHub task references for child
issues so their checkboxes follow issue closures. Preserve unrelated text,
review history and completed tasks. Verify merged PRs before reporting completion.
With authorization to maintain the epic, update only this section when changed.
Otherwise return its proposed diff. Never infer owner decisions from issue status.

After assembly the owner reviews motion, camera extremes, readability and
placement at native scale. Record the accepted revision under `scene`. Only
then propose scene integration. If the scene changes, recheck approval before
filing or releasing. Test the integrated build on controller and record the
outcome under `playtest`. A failed review stays open with observations and
can lead to an approved fix. Keep legacy reviews and their blockers in place,
including Glasswater #163 before #146. Never automatically close a review.

The planner runs on demand and writes only to stdout. The Producer maintains
the epic during sessions. No background service or change to PM permissions
is required.

## Studio art reviews

Once the owner settles the concept and scope, agree on shared dimensions,
palette, placement and motion timing. Give each artist one asset in a fresh
session. Run independent commissions in parallel. The Art Director reviews
the pieces in context, sends specific corrections directly to artists and
checks the revised assembly at native scale and in motion.

Bring the owner one complete composition for final art approval. Include
working preview controls where interaction affects readability. Escalate
earlier only when the work needs a new direction or a decision reserved for
the owner. Keep existing factory dependencies, integration reviews and
physical playtests separate. See the [Settings example](settings/art-review-2.md).
