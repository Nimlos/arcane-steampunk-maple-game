# Pools in the ferns · Environment study 01

One 640 × 360 view for [Waterfall forest H3](../../../production/fern-pools/brief.md),
drawn against [concept 01](../../targets/pools-in-the-ferns-v1.png).
The [scene layout](../../scenes/fern-pools/scene.json) gives the full back-to-front
list of anchors, sizes, offsets and repeated placements. Follow the
[scene instructions](../../scenes/README.md) to render or open the layout.
Use **Compare** for the approved concept, **Play** for the cycle and the
layer controls to check individual parts. This is a fixed shot. The
layers stay registered when the inspection camera moves.

Of 47 unique environment pieces, 30 are new, 16 adapt earlier work and
one reuses the morning sky. The first assembly used the orchard sun
shafts unchanged. They disappeared against the pale cliffs, so the
second pass concentrates the rays in the opening of the root.

Each new or adapted Lua study has a same-name PNG. The 114 placements
include 67 additional instances. Of the 47 pieces, 22 are animated and
25 are still. Widths in the tables are for one frame. A strip marked 12f
runs left to right with 200 ms per frame.

## Attachment and motion

The broad pool spills first, followed by the spring and high pools.
At 2400 ms the composition returns to the first pose. All three groups
use the [same bend and water drawing routines](../../../../assets/arcane/fern_pools.lua).
Keep the surface, lip, spill and impact effects in step with the stalk.
The fill follows the rim as the leaf bends, then recedes while the
leaf springs up. Each spill starts in the preceding pose, runs for three
poses, breaks and leaves a short tail. Mist and foam remain separate.

| Pool | Stalk base | Water centre | Spill origin | Stream contact | Clip offset | Review time |
|---|---|---|---|---|---|---|
| High | 121,211 | 156,120 | 198,120 | 215,239 | 800 ms | 1600 ms |
| Broad | 260,254 | 313,150 | 369,150 | 412,239 | 0 ms | 0 ms |
| Spring | 477,255 | 507,187 | 536,187 | 553,239 | 1600 ms | 800 ms |

The stream passes behind the dry bank. Keep the y260 walk line unobstructed.
Try hiding the surfaces, drips, spills, spray, rings, impact foam and spill
reflections. The high shelter, broad fan and paired curls should still
read. The near current and stones are for the unmasked view. A 54 px HUD
obscures the bottom of the composition. Traveller scale tests use a 48 px
actor with its feet on the grass and are excluded from the layers.

## Forest and valley

| # | Part | Source | Size | Uses | Treatment |
|---|---|---|---|---|---|
| 1 | Morning sky | [morning-sky](../glasswater-morning-sky/morning-sky.lua) | 640 × 360 | 1 | Reuse |
| 2 | Stepped forest ridge | [ridge](ridge.lua) | 640 × 210 | 1 | New |
| 3 | Distant waterfalls | [falls](falls.lua) | 142 × 110 · 12f | 1 | Adapt from [falls](../expedition-falls/falls.lua) |
| 4 | Umbrella trees | [trees](trees.lua) | 640 × 213 | 1 | New |
| 5 | Understory | [understory](understory.lua) | 640 × 130 | 1 | New |
| 6 | Valley mist | [mist](mist.lua) | 640 × 129 | 1 | New |
| 7 | Sun shafts | [rays](rays.lua) | 182 × 143 | 1 | Adapt from [sun](../expedition-orchard-air/sun.lua) |

## Root shelter and canopy

| # | Part | Source | Size | Uses | Treatment |
|---|---|---|---|---|---|
| 8 | Sheltering root | [arch](arch.lua) | 395 × 260 | 1 | New |
| 9 | Right bough | [bough](bough.lua) | 205 × 58 | 1 | New |
| 10 | Crown foliage | [crown](crown.lua) | 144 × 64 | 3 | New |
| 11 | Moss curtain | [moss](moss.lua) | 64 × 55 | 5 | Adapt from [grotto](../expedition-grotto/grotto.lua) |
| 12 | Hanging fern | [hanging](hanging.lua) | 47 × 60 · 12f | 4 | New |
| 13 | Root mana | [mana](mana.lua) | 130 × 154 · 12f | 1 | Adapt from [pulse](../caelbridge-vein/pulse.lua) |
| 14 | Rain strings | [rain](rain.lua) | 14 × 80 · 12f | 6 | Adapt from [falling](../caelbridge-dew/falling.lua) |

## Fern pools and spills

| # | Part | Source | Size | Uses | Treatment |
|---|---|---|---|---|---|
| 15 | Shelter cup | [high](high.lua) | 155 × 140 · 12f | 1 | New |
| 16 | Broad cup | [broad](broad.lua) | 210 × 145 · 12f | 1 | New |
| 17 | Spring cup | [spring](spring.lua) | 154 × 110 · 12f | 1 | New |
| 18 | Forked fiddlehead | [twin](twin.lua) | 52 × 122 | 1 | New |
| 19 | High pool surface | [high-water](high-water.lua) | 102 × 21 · 12f | 1 | New |
| 20 | Broad pool surface | [broad-water](broad-water.lua) | 138 × 23 · 12f | 1 | New |
| 21 | Low pool surface | [low-water](low-water.lua) | 80 × 17 · 12f | 1 | New |
| 22 | High pour | [high-pour](high-pour.lua) | 40 × 133 · 12f | 1 | New |
| 23 | Broad pour | [broad-pour](broad-pour.lua) | 68 × 108 · 12f | 1 | New |
| 24 | Low pour | [low-pour](low-pour.lua) | 38 × 62 · 12f | 1 | New |
| 25 | Impact foam | [foam](foam.lua) | 76 × 25 · 12f | 3 | Adapt from [plume](../caelbridge-mist/plume.lua) |
| 26 | Flying spray | [spray](spray.lua) | 90 × 48 · 12f | 3 | New |
| 27 | Contact ring | [ring](ring.lua) | 74 × 13 · 12f | 4 | New |
| 28 | Rim drips | [drips](drips.lua) | 34 × 47 · 12f | 3 | Adapt from [falling](../caelbridge-dew/falling.lua) |
| 29 | Receiving stream | [stream](stream.lua) | 640 × 34 · 12f | 1 | Adapt from [water-surface](../glasswater-water-surface/water-surface.lua) |
| 30 | Spill reflection | [spill-light](spill-light.lua) | 68 × 19 · 12f | 3 | New |

## Dry bank

| # | Part | Source | Size | Uses | Treatment |
|---|---|---|---|---|---|
| 31 | Grass ledge | [bank](bank.lua) | 640 × 64 | 1 | Adapt from [trail](../expedition-trail/trail.lua) |
| 32 | Exposed roots | [roots](roots.lua) | 51 × 39 | 4 | Adapt from [trail](../expedition-trail/trail.lua) |
| 33 | Low grass | [grass](grass.lua) | 640 × 17 | 1 | New |
| 34 | Shade fern | [shade](shade.lua) | 66 × 44 | 5 | New |
| 35 | Sunlit fern | [fern](fern.lua) | 78 × 54 | 6 | New |
| 36 | Coral flowers | [coral](coral.lua) | 41 × 35 | 9 | New |
| 37 | Lilac spikes | [lilac](lilac.lua) | 24 × 40 | 4 | New |
| 38 | Bank boulder | [boulder](boulder.lua) | 59 × 44 | 3 | Adapt from [grotto](../expedition-grotto/grotto.lua) |

## Near stream and foreground

| # | Part | Source | Size | Uses | Treatment |
|---|---|---|---|---|---|
| 39 | Near current | [current](current.lua) | 640 × 49 · 12f | 1 | Adapt from [water-surface](../glasswater-water-surface/water-surface.lua) |
| 40 | Sun glitter | [glitter](glitter.lua) | 640 × 48 · 12f | 1 | Adapt from [ripples](../caelbridge-ripples/ripples.lua) |
| 41 | Shore seam | [shore](shore.lua) | 640 × 10 | 1 | Adapt from [waterline](../glasswater-waterline/waterline.lua) |
| 42 | Mossy outcrop | [outcrop](outcrop.lua) | 66 × 29 | 4 | Adapt from [waterline](../glasswater-waterline/waterline.lua) |
| 43 | Low stone | [stone](stone.lua) | 34 × 12 | 7 | Adapt from [waterline](../glasswater-waterline/waterline.lua) |
| 44 | Stone wake | [wake](wake.lua) | 86 × 13 · 12f | 8 | New |
| 45 | Left framing fern | [left](left.lua) | 119 × 83 | 1 | New |
| 46 | Right framing fern | [right](right.lua) | 106 × 89 | 1 | New |
| 47 | Near blue fronds | [blue](blue.lua) | 68 × 35 | 2 | New |
