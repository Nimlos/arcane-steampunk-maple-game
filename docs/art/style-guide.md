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

## Human NPCs

Use this standard for human NPCs in every district, hunting ground and
interior, including background residents and speakers. Start with the
[first idle pose of the playable Traveller](studies/first-crossing-motion/traveller.png)
and the [approved station conductor](studies/caelbridge-conductor/conductor.png).
The leftmost 64 × 64 cell of the Traveller strip is the gameplay reference.
The conductor shows how to draw another person in the same style. The
[orange marsh concept](../../assets/concept/orange-marsh-landing/render.png)
remains a reference for the setting.

### Brief one character

**One asset per artist session.** Give each NPC a fresh artist session.
Keep the character's poses and revisions together. Assign every other person
and independently placed prop separately. Agree where hands meet shared
objects before drawing. The compositor places the finished layers.

Each brief includes both reference images above, the destination scene,
role, action, facing, build, costume cue, canvas size, local anchor and its
world position. Specify any hand, seat or counter contacts and which layer
owns the object. Name the editable Lua and transparent PNG to deliver.
For example, the [tea seller](studies/caelbridge-tea/tea.png) holds her palm
under the saucer at world (150, 248). The [customer](studies/caelbridge-buyer/buyer.png)
reaches for the handle at (155, 244). The [cabin](studies/expedition-saloon/passengers.lua)
supplies the cup once.

### Proportions and pose

Start a standing adult at about 48 px from crown to sole, with an 8 × 8 px
head before hats or loose hair. Use a high waist, long legs, narrow boots
and a clear gap between the feet. The Traveller and conductor each span
14 px across both boots. The conductor's low cap adds three rows.

Use zero-based pixel rows, increasing downwards. The floor is the first row
below the soles. For comparison, move the Traveller down eight rows on the
sheet and align the anchors. Keep both drawings at one source pixel per game
pixel. The rows below describe a straight adult at the Traveller's height.

| Landmark | Idle cel, anchor (32, 56) | Standing study, anchor (24, 64) |
| --- | --- | --- |
| Head grid including hair at the crown | 8–15 | 16–23 |
| Eye | 12 | 20 |
| Collar and shoulder | 16–19 | 24–27 |
| Waist strap | 26–27 | 34–35 |
| Hip joint and hanging equipment | 29–33 | 37–41 |
| Knees | 40–41 | 48–49 |
| Sole | 55 | 63 |

The last column translates the Traveller to a 48 × 64 study canvas.
The conductor uses that canvas with a lower coat belt at rows 39–40.
Keep each scene's assigned canvas and anchor. Registered bodies and gear
still use the skeleton below.

Vary height, age and build deliberately. A
[porter](studies/caelbridge-porter/porter.png) leans into the load, a
[reader](studies/caelbridge-reader/reader.png) bends at the hips and knees
to meet the seat, and a [clerk](studies/caelbridge-clerk/clerk.png) keeps
the same head scale above the counter. Draw the upper body at full scale
before cropping. Compare cropped figures at the shoulder line.

### Face, light and character

- Build the profile around one dark eye pixel, a short nose and a clear
  break between jaw and collar. A brow, curl or whisker can carry age.
- Keep the outer contour one pixel wide. Let colour planes meet inside
  the clothing. Group shadow on the far side and use small upper-left
  highlights. Separate fingers from the object they hold.
- Load `require("palette")`. See the [Traveller source](studies/first-crossing-motion/traveller.lua)
  and [conductor source](studies/caelbridge-conductor/conductor.lua) for
  the warm skin steps, deep plum study ink (`#21182f`), `outline` eye and
  small `milk` and `sun` accents. These local study colours stay in studies.
  Registered assets follow the master palette and outline rules.
- Give each person an original silhouette, stance and expression. Let one
  action convey the job. The conductor offers his open ledger. If a role
  disappears at 1×, clarify the gesture or simplify the costume before
  adding facial detail.

### Review beside the Traveller

1. Show the candidate, Traveller idle and conductor at 1× on a common
   floor. Check the eye line, proportions, weight and action. For seated
   or cropped poses, show where the body meets its support.
2. Enlarge all three by the same integer factor with nearest-neighbour
   scaling. Inspect the jaw, shoulder width, belt, knees, contours and
   light. The [joint helper](../../assets/arcane/pose.lua) shows the
   Traveller's knee, ankle and toe construction.
3. Review the assembled scene at 640 × 360 with the Traveller nearby.
   Check contact points, occlusion, contrast and the approach and dialogue
   views where applicable. Check moving poses through their full cycle.
   If placement is pending, carry this check to the compositor and director.
4. Send specific corrections to that character's artist and recheck the
   result before presenting the cast. Keep the comparison with the handoff.

## Sizes

Canvas sizes per kind live in `assets/kinds.json`. The art lint checks them.

- `body` and `gear`: 64x64, the skeleton's canvas. The character is about 48 px tall.
- Tile size is **Open** until the first art direction session (16 or 32 px).
- `prop` and `creature` sizes are set in the first session.

## The palette

The master world colours live in `assets/palette.lua`, in named ramps.
Sprites load it with `require("palette")`. Art lint rejects colours outside
the master palette for registered assets.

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
| [First Crossing idle](studies/first-crossing-motion/traveller.png) and [station conductor](studies/caelbridge-conductor/conductor.png) | both | [Human NPCs](#human-npcs) at gameplay scale | approved 2026-12-21 as the human NPC style references |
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
