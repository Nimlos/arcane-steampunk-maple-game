---
name: character-design
description: Design and render original aetherpunk player characters and NPCs from a role, district, class, or outfit brief. Use for side-view pixel sprite studies, character revisions, and visuals for skeleton-compatible bodies and gear.
---

# Character design

Turn a role or character brief into editable pixelaite Lua and transparent sprite art. Read `docs/art/style-guide.md`, `tools/pixelaite/CLAUDE.md`, and the world and art direction in `docs/vision.md`. Start from the user's pose, props and references. When details are open, derive the costume from the character's job, district and materials.

For new art and revisions apply [art refinement](../art-refinement/SKILL.md) at gameplay scale. Compare the face, clothing and hand contacts through the requested poses.

## Before drawing a human NPC

Open the [Human NPCs guide](../../../docs/art/style-guide.md#human-npcs)
and inspect both the First Crossing idle cel and station conductor at 1×.
Work on one asset per fresh artist session, including its own poses and
corrections. Keep the 8 × 8 px head scale of a 48 px adult when bending,
sitting or cropping at a counter. Use the brief's facing, support and
contact points. Make the character distinct through action and silhouette.

## Design the pose and silhouette

- Use the requested side-on pose. When the brief leaves it open, start standing and facing right with a clear head, torso, hands and feet. Build the pose in broad color clusters under the upper-left light. Use a single strong silhouette cue for the role, such as a dock mechanic's valve key, and leave open space between the tool and the body so it reads.
- For the player, use the approved beginner in `docs/art/studies/first-crossing-motion/` for the playtest. Keep a lean 47–48 px standing silhouette at 1× on a 64×64 canvas, anchor (32,56), sole row 55. Compare face, collar, mantle and satchel against Idle.
- Show a character's work and surroundings through specific details, such as a patched coat and brass key, or a maintained uniform and polished fitting. Use dark-purple liquid mana when equipment actually contains it. Show corruption only when the brief calls for it.
- Carry the pose into any requested animation. Keep the feet aligned to a common ground line for grounded frames. Check each prop's connection to the hand through the motion.

## Choose the asset path

For a study, put a named Lua source under `docs/art/studies/<name>/`. Load `require("palette")`. Give equipment and handheld objects their own Lua layers when they need independent revisions.

For a registered body or swappable equipment, follow the sibling `sprite` skill. Use the 64×64 canvas, layer order, named anchors, and existing stand and walk frames in `assets/skeleton.lua`. Draw gear relative to its anchors and preview it on the body across every frame. Use a concept study for a character whose production art kind is still open.

## Render and review

Render with `<art> study docs/art/studies/<name>/<stem>.lua` using the project Python and `tools/art/art.py`. In a worktree use the main checkout's runner with `--root` pointing to the worktree. Inspect the adjacent transparent PNG at 1× and check the feet and silhouette against available scenery. For animation follow `assets/arcane/animation.md`, inspect each tag with `<art> motion`, and document transitions and timing in the study README. Deliver the Lua and PNG together and run `<art> lint`.

For human NPCs, include the 1× comparison beside the Traveller and conductor
in the handoff. Follow the guide's enlarged and in-scene checks. Use the
foreground generator's 640 × 360 preview when scenery is available. Record
any scene checks that still need the assembled layers.

## Share previews with the owner

In an interactive studio session, publish the character in context and any motion study
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
