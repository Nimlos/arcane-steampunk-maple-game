---
name: character-design
description: Design and render original aetherpunk player characters and NPCs from a role, district, class, or outfit brief. Use for side-view pixel sprite studies, character revisions, and visuals for skeleton-compatible bodies and gear.
---

# Character design

Turn a role or character brief into editable pixelaite Lua and transparent sprite art. Read `docs/art/style-guide.md`, `tools/pixelaite/CLAUDE.md`, and the world and art direction in `docs/vision.md`. Start from the user's pose, props and references. When details are open, derive the costume from the character's job, district and materials.

## Design the pose and silhouette

- Draw a side-on standing pose first for a visual study. Face right by default, with a clear head, torso, hands and feet. Build the pose in broad color clusters under the upper-left light. Use a single strong silhouette cue for the role, such as a dock mechanic's valve key, and leave open space between the tool and the body so it reads.
- For a human study, start with roughly 24 pixels of standing height and preview at 2× nearest-neighbor for roughly 48 pixels in the game. Leave transparent room around the pose. Use the existing warrior study in `spikes/art-skill-studies/warrior/` as a reference when available. Keep the warrior's single sword visible when that character is the subject.
- Show a character's work and surroundings through specific details, such as a patched coat and brass key, or a maintained uniform and polished fitting. Use dark-purple liquid mana when equipment actually contains it. Show corruption only when the brief calls for it.
- Carry the pose into any requested animation. Keep the feet aligned to a common ground line for grounded frames. Check each prop's connection to the hand through the motion.

## Choose the asset path

For a design study, use a separate temporary folder named for the character. Write `sprite.lua` with `require("palette")` and an `asset.json` with `"kind":"concept"` and the appropriate `"pole"` of `"good"`, `"evil"` or `"both"`. Give equipment and handheld objects their own Lua layers when they need independent revisions.

For a registered body or swappable equipment, follow the sibling `sprite` skill. Use the 64×64 canvas, layer order, named anchors, and existing stand and walk frames in `assets/skeleton.lua`. Draw gear relative to its anchors and preview it on the body across every frame. Use a concept study for a character whose production art kind is still open.

## Render and review

Run the repository art renderer with the project's Python environment. In a factory worktree, use the main checkout's runner with `--root` pointing to the worktree.

```sh
.venv/bin/python tools/art/art.py render /path/to/character-study
```

Open `preview.png` and check the silhouette and hand contact. `render.png` holds the transparent sprite, with frames placed left to right for an animation. For a low-resolution standing study, double the single frame with nearest-neighbor and export it as `sprite-at-game-scale.png`. When the matching scenery is available, use the foreground generator's preview to place the sprite on a floor in a 640×360 scene. Check that the role can be read beside the player and that the feet meet the floor. Deliver the Lua and transparent sprite with the in-scene preview or the comparison sheet.
