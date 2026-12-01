# Style guide

This guide locks the look of the game, so every sprite, from the friendliest town to the
most corrupted cave, looks like it belongs to the same world. It is the index of the art
lock: the rules here, the master palette, the concept sheets, and the golden pixel set.

New art is checked against the lock twice. The art lint (`tools/art/art.py lint`) checks
what a rule can decide. The art reviewer judges the rest against this guide and the golden
set.

Only the owner approves changes to the lock, through `/art-direction`. Factory jobs can't
change these files: the gate fails any branch that does.

## The world thread

The world's art direction is **aetherpunk**. The first approved reference is an
ordinary journey aboard a koi-shaped ferry. From the quay, passengers and cargo
are visible through the curved glass hull. The vessel floats steadily with its
fins slightly tilted to steer. Inside, clear pipes let a passenger trace the
dark-purple liquid mana that supplies lift down to a fitting in the floor.

- "Good" and "evil" places describe how a place feels, not how much light it has. A good
  place can be dark, and an evil place can be bright.
- Brass and copper machinery and arcane power run through everything in the world. That
  shared material is what binds the world together.
- Every creature, prop, and building carries both ingredients. A region's mood shows in
  their **condition** and in **how they're used**. A well-made steampunk golem powered by
  arcane energy belongs in a good place. A monster in an evil cave is part creature and
  part machine.

Every sprite must answer two questions:

1. Does it carry brass or copper machinery and arcane power?
2. Does their condition match the mood of the place it belongs to?

## Pixel art

Draw the game world and new world concept scenes in pixel art with pixelaite.
Review a full scene at the game's native 640×360. In the first valley study,
broken bands of rock describe the nearest ledge, while distant peaks use broad
shapes and fewer shades. [Drifting stone valley, draft](../../assets/concept/drifting-stone-valley-pixel/render.png).

## Frontier landscapes

The frontier is a vast landscape with small pockets of invention. In a wide
view, the land and sky give the scene its shape. A ferry landing or a cluster of
workshops can draw the eye across a valley. Leave enough open country around
it for the player to feel the distance.

The wilderness itself can look openly magical, even far from any settlement.
A flock of stones hanging above a ridge is one example.

## Condition by mood

**Proposal: confirm in the first art direction session.**

| | Good places | Evil places |
|---|---|---|
| Metal | Polished brass, warm copper | Tarnished, green with verdigris, rusted iron |
| Runes | Clean teal and violet glow, carved with care | Cracked, leaking, a sicker glow (violet pushed toward magenta) |
| Machines | Built, tended, serving people | Fused with flesh, scavenged, broken |

## Light, outline, and shading

- Light comes from the top left, on every sprite.
- Shade along the light direction, never around the outline of the shape (no pillow
  shading). `shade()` in `assets/skeleton.lua` does this for character parts.
- Outline with the palette's `outline` colour, and keep a 1 px margin so the outline fits.
- Critique every sprite against pixelaite's checklist in `tools/pixelaite/CLAUDE.md`.

## Sizes

Canvas sizes per kind live in `assets/kinds.json`. The art lint checks them.

- `body` and `gear`: 64x64, the skeleton's canvas. The character is about 48 px tall.
- Tile size is **Open** until the first art direction session (16 or 32 px).
- `prop` and `creature` sizes are set in the first session.

## The palette

Every colour lives in `assets/palette.lua`, in named ramps. Sprites load it with
`require("palette")`, and the art lint rejects any colour outside it.

The palette is seeded from spike 1. The verdigris, rust, and corrupted rune ramps are
added in the first art direction session.

## Golden set

The golden set is the primary reference: the art reviewer compares new sprites with it,
and `art.py render` puts it next to every new sprite on the comparison sheet.

| Asset | Pole | Demonstrates | Status |
|---|---|---|---|
| [Koi ferry from the quay](../../assets/concept/sky-fish-passage/render.png) and [passenger cabin](../../assets/concept/sky-fish-interior/render.png) | — | World concept reference for glass construction, exposed pipework, and liquid mana in everyday transport | approved 2026-12-01 |
| `assets/skeleton.lua` | both | Canvas, frames, draw order, and anchors every gear piece draws against | draft (ported from spike 1) |
| `assets/golden/body` | both | The player's base body | draft (ported from spike 1) |
| `assets/golden/hat` | good | Rigid gear on one anchor | draft (ported from spike 1) |
| `assets/golden/coat` | good | Fitted gear that follows the arms | draft (ported from spike 1) |
| `assets/golden/sword` | good | A weapon in the front hand | draft (ported from spike 1) |

Still to come in the first session: a good and an evil concept sheet under
`assets/concept/`, and a tile, a prop, and a creature for each pole, plus one piece of
gear from the evil pole.

## How the lock changes

1. Run `/art-direction` and say what you want to change.
2. The art director proposes the change and shows the render.
3. The change is approved only when the owner says so. The art director then writes
   "approved" and the date in the golden set table.
