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

Wildlife can be wholly organic. Builders borrow forms and movements from
wildlife to suit a machine's job. The ferry takes the shape of a whole koi.
A freight crane can borrow just the folding reach of a heron's neck. Local
materials give settlements their character. The same kind of invention can
belong in a timber house or a home cut into rock.

Healthy mana is a dark-purple liquid in the wild and in machinery. Give it
weight, a curved surface and a glint of light. A bead can creep up wet stone.
In a machine, clear glass and exposed metal fittings let the player trace its
path. Brass and copper are familiar choices among the available metals.

## Pixel art

Use a straight side-on, orthographic view throughout the scene, including the
background. Draw each structure in one elevation. A shelter's posts share a
baseline and its eaves sit level. Show distance through overlap, scale and
contrast. Keep roof surfaces and offset rear posts out of view.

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

Give each region a memorable colour drawn from its plants, water or stone.
Sightlines can change the mood within that palette. A marsh feels open beside
the quay and close where the reeds rise overhead. Let movement travel through
a patch of landscape, then pause long enough for a creature's gesture to read.

## Danger and corruption

A healthy place can be dangerous in full daylight. Show an animal's strength
in its build and stance. A ram lowering its horns should read at game scale.

Corruption makes forked growths that cross material boundaries and distort
silhouettes. Use a sharp magenta edge at the actively spreading tips. An old
scar keeps the fork after the colour fades. Age, tarnish and repairs also
belong in welcoming places.

## Light, outline, and shading

- Light comes from the top left, on every sprite.
- Shade along the light direction, never around the outline of the shape (no pillow
  shading). `shade()` in `assets/skeleton.lua` does this for character parts.
- Outline with the palette's `outline` colour, and keep a 1 px margin so the outline fits.
- Critique every sprite against pixelaite's checklist in `tools/pixelaite/CLAUDE.md`.

Compose each playable scene so the player can trace the main floor and see
where each raised platform begins and ends at 640×360. Give walkable tops a
crisp edge with a darker face beneath. Keep reeds, props, and support braces
clear of takeoff and landing edges. Use softer contrast on scenery at other
depths, and check the route with the player sprite standing on the floor.

Draw people with slightly exaggerated proportions at about 48 px tall. A head
roughly a quarter of that height, readable hands and substantial boots help
a pose carry the action. The orange marsh landing studies a mechanic at a
valve beside a heron-inspired crane. [Pixel concept, draft](../../assets/concept/orange-marsh-landing/render.png).

## Sizes

Canvas sizes per kind live in `assets/kinds.json`. The art lint checks them.

- `body` and `gear`: 64x64, the skeleton's canvas. The character is about 48 px tall.
- Tile size is **Open** until the first art direction session (16 or 32 px).
- `prop` and `creature` sizes are set in the first session.

## The palette

Every world colour lives in `assets/palette.lua`, in named ramps. Sprites load it with
`require("palette")`, and the art lint rejects any colour outside it.

The palette is seeded from spike 1. The verdigris, rust, and corrupted rune ramps are
added in the first art direction session.

### Settings 01 UI palette B

Owner approved 16 December 2026 for the [Settings 01 proof](../production/settings/production-plan.md).
This table is the authoritative source for the generated Settings role table.
Keep the keys stable and preserve exact sRGB bytes. Use these solids only for
Settings surfaces, labels, player skill identifiers and preview warnings.
Gradients, tinting, coverage and alpha are derived rendering operations.
The preview environment and travellers use the world palette above.
Keep all 16 UI roles out of world sprite validation and shared combat art.

| Key | Role | sRGB |
|---|---|---|
| `top` | Enamel top | `#2C1E40` |
| `mid` | Enamel middle | `#171530` |
| `base` | Enamel foot | `#0E0E24` |
| `field` | Recess | `#101029` |
| `shade` | Brass shadow | `#835739` |
| `light` | Brass edge | `#F1AE4E` |
| `focus` | Focus fill | `#49304B` |
| `gold` | Focus and You | `#FFDA87` |
| `text` | Ivory | `#FFF1D2` |
| `muted` | Supporting copy | `#CCBEDF` |
| `mint` | Party and Applied | `#84E7D0` |
| `lilac` | Others | `#DFAFFF` |
| `red` | Warning ground | `#A01935` |
| `rim` | Warning rim | `#FFCB81` |
| `badge` | Warning badge | `#9B192A` |
| `mark` | Warning symbol | `#FFF3B7` |

### Character 03 palette A

Owner approved 17 December 2026 for the Character screen (#120) only.
Use the [approved assembly](../production/character/review/character-120-assembly.html)
as the colour reference for the interface, Liora in all three equipment
poses and the Caelbridge backdrop and terrace. Preserve the source sRGB
values and alpha in the 24 Character PNGs listed in its `assetPaths` table.
Keep the shared brass atlas unchanged. Match the assembly's text, focus,
effects, shadows and idle colours in motion and at rest.

This exception applies only inside Character. Gameplay travellers, gear
and scenery still use the world palette. Settings retains its own 16 roles.
See the [production decision](../production/character/art-direction.md#production-palette-a)
for the reference checksum and review criteria.

## Golden set

The golden set is the primary reference: the art reviewer compares new sprites with it,
and `art.py render` puts it next to every new sprite on the comparison sheet.

| Asset | Pole | Demonstrates | Status |
|---|---|---|---|
| [Koi ferry from the quay](../../assets/concept/sky-fish-passage/render.png) and [passenger cabin](../../assets/concept/sky-fish-interior/render.png) | — | World concept reference for glass construction, exposed pipework, and liquid mana in everyday transport | approved 2026-12-01 |
| [Pumping-station HUD](../../assets/concept/pumping-station-hud/render.png) | — | Dedicated bottom strip, readable meters and gamepad prompts, and an overhead monster health bar | approved 2026-12-03 for the first HUD trial |
| [Arcane golem](../../assets/concept/arcane-golem-study/render.png) and [scale preview](../../assets/concept/arcane-golem-study/scene.png) | both | Dark red stone, blue-green arcane channels, and a chest crystal in a 55 px patrol pose | approved 2026-12-03 as a visual study |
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
