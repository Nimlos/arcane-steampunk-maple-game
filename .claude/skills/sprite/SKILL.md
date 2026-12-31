---
name: sprite
description: Use when drawing or changing any pixel art for the game - a sprite, tile, creature, prop, or piece of gear under assets/ - including factory art jobs and golden assets drawn during art direction. Runs pixelaite's render and critique loop against the art lock.
---

# Sprite

You draw one pixel art asset as a Lua script, render it, critique the render against the
art lock, and repeat. The lock decides the look; your job is to make the asset belong to
the same world as the golden set.

For new sprites and redraws use [art refinement](../art-refinement/SKILL.md)
when available. In an isolated factory workspace use the supplied brief.
Check the silhouette at 1×, keep highlights attached to moving surfaces
and inspect support, contact and recovery through the whole motion.
Preserve existing anchors and timing on a visual redraw.

## Where you run it

The art runner needs a Python with `lupa` and pixelaite's `px.lua`. Only the main
checkout has them. Below, `<art>` stands for the runner command:

- **In the main checkout** (an `/art-direction` session):
  `<art>` is `.venv/bin/python tools/art/art.py`.
- **In a factory worktree** (a builder job): run the main checkout's runner against the
  worktree. From the worktree, `<art>` is
  `<main checkout>/.venv/bin/python <main checkout>/tools/art/art.py --root "$PWD"`.
  This is the same runner the gate lints with. Don't create a `.venv`, initialize the
  submodule, or install anything in the worktree. Read pixelaite's files from the main
  checkout: `<main checkout>/tools/pixelaite/CLAUDE.md`.

## Read the lock first

1. `docs/art/style-guide.md`: the world thread, the condition by mood, light, outline,
   sizes, and the golden set.
2. `assets/palette.lua`: the only colours you may use.
3. The golden assets for your brief's pole (`good`, `evil`, or `both`): their
   `render.png` files under `assets/golden/`, and their `sprite.lua` for technique.
4. `tools/pixelaite/CLAUDE.md`: the `px` API, the critique checklist, and the techniques
   that work.

Never edit a lock file: the style guide, `assets/palette.lua`, `assets/skeleton.lua`,
`assets/kinds.json`, or anything under `assets/golden/` or `assets/concept/`. A factory
gate fails any branch that does. If the asset can't be drawn without a lock change, stop
and say which change you need.

The one exception: during an `/art-direction` session, the owner may ask you to draw a
golden asset. Then you write under `assets/golden/`.

For human NPCs, follow the **Human NPCs** section of `docs/art/style-guide.md`.
Use one fresh artist session per asset. Check the figure at 1× beside the
Traveller idle cel and conductor. Standalone NPC studies use the study
workflow in `character-design` or the factory artist instructions. The
registered body and gear workflow follows below.

## Set up the asset

- Creatures, props, and tiles go in `assets/sprites/<name>/`. Gear goes in
  `assets/gear/<name>/`.
- Write `asset.json`: `{"kind": "<kind>", "pole": "good" | "evil" | "both"}`. The kind
  must be in `assets/kinds.json`, which sets its canvas size.
- Start `sprite.lua` with the brief as a comment: subject, size, pole, and game use.
- A sprite builds its own canvas with the master palette:
  `local s = px.sprite{ w = W, h = H, palette = require("palette") }`.
- Gear loads the skeleton and draws only its own layers, relative to the anchors, never
  to absolute pixels:

  ```lua
  local sk = require("skeleton")
  local s = sk.sprite()
  sk.each(s, "hat", function(c, a) draw(c, a.head_top[1], a.head_top[2]) end)
  return s
  ```

  Every layer must be in the skeleton's draw order (`sk.order`) and drawn in every frame.
  `assets/golden/hat` (rigid gear) and `assets/golden/coat` (fitted gear) show both
  kinds.

## The loop

1. Render: `<art> render assets/<group>/<name>`. It writes
   `render.png` and `preview.png`.
2. Read `preview.png`. It's the comparison sheet: gear worn on the golden body in every
   frame, or the sprite next to the golden assets of the same pole, at 4x and 1x.
3. Critique. Write the top problems down before you change anything, naming pixel
   coordinates:
   - pixelaite's checklist: silhouette, light, palette, outline, lines, noise, no pillow
     shading, and animation;
   - the style guide's rules on light, outline, and shading;
   - **the world thread:** does it carry brass or copper machinery and arcane power,
     and does their condition match the pole?
   - **the golden set:** does it sit next to the golden assets as if one artist drew both?
     Compare outline weight, shading depth, detail density, and saturation.
4. Fix the top 1 to 3 problems with local edits. Don't rewrite the script when a local
   fix is enough.
5. Repeat from step 1.

Stop when the critique finds nothing that breaks a rule, or after about 8 renders. Say
what is still weak.

## Finish

Run `<art> lint assets/<group>/<name>`. It must pass: it
checks the palette, the canvas size, deterministic renders, that `render.png` matches the
script, and for gear the skeleton rules. Each finding names the fix.

Commit `asset.json`, `sprite.lua`, and `render.png`. Never commit `preview.png`.

## Share previews with the owner

In an interactive studio session, publish the comparison sheet or animated strip
through the [private review desk](../../../docs/production/art-previews.md) with
`tools/art/review publish`. Include the artist, issue when available and
one review question. Use `director` for an internal handoff and `owner`
when ready for the owner's decision. Verify the printed revision link and
share it privately in the session. Reuse the slug for corrections. After
explicit feedback, update the exact local revision with `tools/art/review stage`.
Keep public evidence and formal approvals separate. Factory workers and
read-only sessions leave publication to the supervising artist.
