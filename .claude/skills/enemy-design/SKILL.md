---
name: enemy-design
description: Use when designing or revising original aetherpunk enemies, monsters, or bosses for the side-scroller, including side-view pixel sprite studies, encounter previews, and requested motion poses.
---

# Enemy design

Turn an enemy name, habitat, or encounter brief into editable pixelaite Lua and a transparent sprite. Read `docs/art/style-guide.md` and any relevant encounter decisions in `docs/vision.md` and `docs/design/combat.md`. Use `tools/pixelaite/CLAUDE.md` for the drawing API. In a factory worktree, read that file from the main checkout. Carry through the supplied behavior, scale, and setting. Treat inferred visual details as study choices.

## Draw the first pose

- Start with one still pose in strict side view. Face right by default. Choose a silhouette that shows how the enemy carries its weight and which way it moves. Set its apparent size beside the roughly 48 px player at game scale.
- Use anatomy and colors suited to the habitat. Wildlife can be wholly organic. For a machine, let its purpose shape its body and show dark-purple liquid mana where its power supply is visible. Apply the style guide's corruption cues when the brief calls for them.
- Add motion studies when the brief calls for them, such as a patrol stride, a pursuit lean, or an attack windup. Base the poses on the encounter brief. Label explorations of future moves as draft poses. Keep a consistent canvas and ground contact across grounded poses.

## Render and review

For a study, put `sprite.lua` and an `asset.json` with `"kind":"concept"` and a `"pole"` of `good`, `evil`, or `both` in a named draft folder. Use `both` for a study with no specified pole. Load `require("palette")` in Lua. When production art is requested and its kind is registered in `assets/kinds.json`, follow the sibling `sprite` skill for the asset path, canvas, and lint. Use a concept study while the production kind is open.

```sh
.venv/bin/python tools/art/art.py render /path/to/enemy-study
```

In a factory worktree, use the main checkout's Python and art runner with `--root` pointing to the worktree. Open `preview.png` to check the first pose. For a motion study, inspect every pose in the `render.png` frame strip at game scale.

Compose a 640×360 preview beside the player on the intended floor. Use a shared ground line for scale if the scenery is still open. Check footing, facing, and the encounter's important sightlines. For the pumping-station patrol, check how the enemy's height reads against the space above the pipe and whether the intended landing area stays clear.

Deliver the editable Lua, transparent render, and preview. Identify any visual assumptions that matter to the encounter.
