# Art references

See [Scene layouts](scenes/README.md) to compose existing layers and review depth.

For offline concept images, approval and artist handoff, see [Visual targets](targets/README.md).
See [Direct art studies](studies/README.md) for the approved koi, carriage and artist workflow.

Outside work the art director studies for ideas. A reference is inspiration, not part
of the art lock: nothing here overrides `docs/art/style-guide.md`, `assets/palette.lua`,
or the golden set. Keep the game original. Borrow methods and techniques, never a
specific game's names, characters, or art.

## Effects (VFX)

### pixelfx

[patch-gg/pixelfx](https://github.com/patch-gg/pixelfx) is an MIT-licensed library of
244 pixel-art effects, each one a small JavaScript file: fire, impacts, arcane, status
effects, pickups, weather, and transitions. Browse them in the
[pixelfx gallery](https://patch-gg.github.io/pixelfx/). Read `docs/AUTHORING.md` and
`skills/pixelfx/SKILL.md` in that repo.

Use it as inspiration for how the game's effects look and feel. Don't install its
Claude Code skill: it targets JavaScript browser games, uses its own colour ramps and
stock character, and offers to publish games on its maker's platform.

Ideas worth taking into the game's own effects:

- **Colour and light buffers.** Each effect draws solid pixels into one buffer and
  additive glow into a second. In Ebitengine, that maps to a sprite layer plus a light
  layer drawn with additive blending or a Kage shader.
- **Acting for hits.** Attack effects carry their timing as data: a wind-up before the
  effect, a freeze on contact (hit-stop, up to 0.2 s), screen shake, a target reaction,
  and a recovery. Hit timing belongs in `docs/design/combat.md` through
  `/game-direction`.
- **The authoring loop.** Draft three to five versions, render a contact sheet, judge
  it, and fix the worst problem. Do at least three rounds. Then check for loop seams,
  one-shots that don't end empty, and unseeded randomness.
- **The symptom-and-fix table** in its skill: mush at 1x, speckle, floaty motion,
  washed-out glow, smooth vector-like gradients, and their fixes.
- **Seeded randomness.** Every random number comes from a seed, so golden-image tests
  stay stable.

Its reference effects for the quality bar are `melee/sword-slash`, `ice/frost-nova`,
and `explosions/small-explosion`.

The MIT licence allows ports. A port must keep the repo's notices: its `sim.js` adapts
Hugo Duprez's Sprite Fusion effects, and its `act.js` adapts Hollow Crown.

Open questions for the owner, all for `/art-direction`:

- Are effects shaders, sprite sheets, or particles drawn in code? This is the shaders
  item in `docs/pre-production.md`.
- Which palette ramps do effects use, and how strong is glow?
- Do effects get the palette's outline colour?
- Is a spike worth it? A candidate is `spikes/02-fx`: port the three reference effects
  to Go in the game's palette, and measure them on Switch.
