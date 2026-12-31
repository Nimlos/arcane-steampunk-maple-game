---
name: enemy-design
description: Design or revise an Arcane Steampunk monster, variant or boss with the owner. Search the Monster Library, guide a concept discussion, draft a form brief, or produce requested Pixelaite poses and encounter previews.
---

# Enemy design

## Design with the owner

Use [How to design a monster](../../../docs/production/monster-library/design.md)
for concept sessions and its short brief for the handoff. Start from the
player's choice, the habitat or the supplied creature idea. A named hunting
ground is optional.

1. Search the [Monster Library](../../../docs/production/monster-library/tools.md)
   first. Use the repository JSON when the private desk is unavailable.
   Compare the closest forms, their readiness and any gaps. Recommend reuse,
   a distinct form or a new species with a concrete reason.
2. Keep the conversation short. Build on settled decisions and ask one
   meaningful question at a time. Apply the [monster rules](../../../docs/design/monsters.md).
   Never adapt a form's level to a map. Leave unknown levels open.
3. Work through ecology, how the player reads and responds to the creature,
   and its sound from the first concept. Finish with the agreed brief,
   open decisions and a playable check. For a requested draft, label
   assumptions and deliver the draft directly.

A concept discussion ends with design advice. Only draw, edit records,
publish or commission work within the requested scope. For an existing
approved art assignment, continue from its brief and references.

## Prepare a visual study

Read `docs/art/style-guide.md`, `docs/vision.md` and `docs/design/combat.md`.
Use `tools/pixelaite/CLAUDE.md` from the main checkout for the drawing API.
Preserve the supplied behaviour, scale and setting. Label visual assumptions.
Develop the original concept with the Art Director for owner approval.
Agree on behaviour, contact and sound cues with the Game Designer and
Audio Director. Follow the [production stages](../../../docs/production/monster-library/README.md#produce-a-form).
Keep one form and all its clips with one fresh artist.
Update its animation and gameplay sections, including the
[required clips](../../../docs/production/monster-library/README.md#animation-coverage).

For new art and revisions apply [art refinement](../art-refinement/SKILL.md) at gameplay scale. Check the warning silhouette, the release and the return to patrol beside the Traveller.

## Draw the first pose

- Start with one still pose in strict side view. Face right by default. Choose a silhouette that shows how the enemy carries its weight and which way it moves. Set its apparent size beside the roughly 48 px player at game scale.
- Use anatomy and colors suited to the habitat. Wildlife can be wholly organic. For a machine, let its purpose shape its body and show dark-purple liquid mana where its power supply is visible. Apply the style guide's corruption cues when the brief calls for them.
- Add motion studies when the brief calls for them, such as a patrol stride, a pursuit lean, or an attack windup. Base the poses on the encounter brief. Label explorations of future moves as draft poses. Keep a consistent canvas and ground contact across grounded poses.

## Render and review

For studies use `docs/art/studies/<name>/<stem>.lua` with `require("palette")`. Render with the project Python and `tools/art/art.py study <path>.lua`. In a worktree use the main checkout's runner with `--root` pointing to the worktree. Inspect the adjacent PNG at 1×. For registered production assets follow the sibling `sprite` skill.

For animation follow `assets/arcane/animation.md`. Compare the Lantern Moth in `docs/art/studies/first-crossing-motion/` for scale and encounter readability. Inspect every tag with the motion command, checking the enemy's own weight, anticipation, contact and recovery beside the player. Deliver study Lua, PNG and timing notes together and run the art lint.

Compose a 640×360 preview beside the player on the intended floor. Use a shared ground line for scale if the scenery is still open. Check footing, facing, and the encounter's important sightlines. For the pumping-station patrol, check how the enemy's height reads against the space above the pipe and whether the intended landing area stays clear.

Deliver the editable Lua, transparent render, and preview. Identify any visual assumptions that matter to the encounter.

## Share previews with the owner

In an interactive studio session, publish the encounter at gameplay scale and any motion study
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
