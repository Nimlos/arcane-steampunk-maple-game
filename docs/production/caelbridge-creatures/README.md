# Glasswater creature studies

Review the two silhouettes independently at 640 × 360 beside a 48 px traveller.
The owner asked to start with the monsters after the Caelbridge blockout
at `573501b`. This study covers the Orchard and Sluice. Reedbank retains its
[ordinary Dewclaw](../../art/studies/glasswater-ordinary-Dewclaw/). Neither
study changes the game build.

## Owner review · 20 December 2026

### Hollow Sluice

The owner chose to keep the River Ram naturally dangerous and free of
aether corruption. Its heavy shoulders, curled horns and planted hooves
show its strength. When it lowers its head to turn, the pause gives the
traveller time to cross. The [first portrait](ram-v1.png) remains a draft.

### Bellfruit Orchard

The owner chose [Leaf-tailed Dormouse 03](../../art/targets/bellfruit-dormouse-v3.png)
and the bitten bellfruit as the visual direction for Bellfruit Orchard.
The approved concept shows the dormouse eating fruit containing corrupted
aether. The same branching mark appears in the rind, cheek and leaf tip.
Keep the orchard bright so the affected fruit stands out.

The reviewed sources are at `73b09c9bf636cf992575740b534a082712785c38`.
The standalone dormouse review had SHA-256
`fda1bcc188b540044875539a620bb033dbc2e375dad9305e7acd1ea18dd53838`.
The [registered reference](../../art/targets/README.md#bellfruit-orchard--leaf-tailed-dormouse)
preserves the portrait bytes. The harvest quest remains a suggestion.
The shared palette, production sprites and game integration remain open.

## Gameplay review

| Study | Native body | What to check |
| --- | --- | --- |
| [Leaf-tailed Dormouse · 03](../../art/targets/bellfruit-dormouse-v3.png) · [source and timing](../../art/studies/bellfruit-dormouse/) | 20 × 16 | Select **At the fruit** to pause by the bite. Compare the repeated forks on the rind, cheek and leaf tip. |
| [River Ram](ram-v1.png) · [source and timing](../../art/studies/sluice-river-ram/) | 40 × 32 | Play **Jump past**. Does the dip of the head show when the animal changes direction? The pause is a chance to cross. No charge is planned. |

## Look and movement

The built-in image generator produced the two independent portraits for this
review. Each brief asked for a full-body right-facing animal, organic materials,
upper-left daylight and a clear side view.
The [first dormouse](dormouse-v1.png) reached for a fallen bellfruit.
The owner wanted it to look more threatening. The [revised portrait](dormouse-v2.png)
shows the animal guarding its fruit. The small sprite carries that expression
through its low head, gold eye and exposed incisors.
The [third portrait](../../art/targets/bellfruit-dormouse-v3.png) shows how
some bellfruit contain corrupted aether. A drop on the tooth connects the
bite to the branching marks on the cheek, shoulder and tail. The golden
fruit overhead keeps this a localised threat in a healthy orchard.
The encounter rules stay the same.

The ram braces on wet stone with a broken sluice ring behind it. The portraits
explore detail and colour beyond the master palette. Keep them out of game assets.

The two sprite strips are original Pixelaite drawings in the shared palette.
The dormouse's hooked leaf uses the teal ramp. Recoil folds its leaf flat. The
ram's spiral, pale wool and dark legs keep the horn legible against water.
Each strip has 16 cells per direction, with the original creature pose order.
Pursuit advances the same gait by distance at the higher chase speed.
The isolated movement examples loop for comparison. An integrated defeat
would hold its final pose until respawn.

## Rebuild

Run from this directory using the project Go toolchain.

```sh
go run review.go dormouse > /tmp/caelbridge-dormouse-v3.html
go run review.go ram > /tmp/caelbridge-ram.html
```

Open each file locally. Pause and drag the timeline to inspect a step. Use
**Contact areas** to check the creature body and the inset player contact
box. **Face left** changes the enlarged pose gallery. The replay keeps its
simulated direction. At narrow widths the browser scales the native view.

In the orchard, **At the fruit** pauses on step 40. Compare the bite
and the cheek at 6× in **Trace the bite**. **Preview magenta tips** applies
a proposed highlight to the dormouse and [three props](../../art/studies/bellfruit-dormouse/bellfruit.lua)
in the browser. Switch it off for the source colours. The world palette
and the game remain unchanged.

The builder reads local art and writes a standalone HTML file to stdout.
It checks each cell for ground contact on row 55 and containment in the
corresponding body. It records movement with the existing simulation,
creature pose selector and traveller animator. This is a fixed camera at
X320 over the y256 floor. The [temporary setting](../../art/studies/glasswater-field-guide/setting.lua)
uses Glasswater sky, distant banks, reeds, water and current studies.
The shelves are visual guides. These lower-path tests do not load the
complete blockout or replace an integrated controller playtest.

- The Orchard pair starts at x480 and x640. The first meeting at step 136
  leaves 24 px between centres. **Sweep both** starts playback on step 104
  of an approach from x96 with Sweep learned. A press on step 156 deals
  10 to each at 164. The player backs away on step 165.
- The ram starts at x640 facing left for the jump test. It turns at x548
  after 123 steps. The traveller jumps from x496 and lands at x598.5
  exactly 41 steps later, at 100 HP. **Key moment** pauses at step 144
  above the horn. The normal patrol uses the default starting direction.

Future integration must select the animal by species so the existing ordinary and tough Dewclaws keep their artwork.

## Dormouse portrait revisions

The built-in image generator used `dormouse-v1.png` as its source and saved the
result as `dormouse-v2.png`. The sprite remains hand-authored in Pixelaite.

<details>
<summary>Portrait edit prompt</summary>

> Use case: precise-object-edit. Revise this original fantasy game creature concept painting. Change the mouse itself to make it instantly much more THREATENING, dangerous and feral. Keep the same gorgeous high-detail pixel painting medium, daylight, side-on right-facing full-body framing, mossy ledge, golden bellfruit and magical autumn orchard background. Keep the orchard beautiful and bright. The leaf-tailed dormouse is fiercely guarding the fallen fruit, glaring toward the right at an intruder outside the picture. No longer holding it. Low aggressive forward crouch on four paws with hooked claws dug into moss, weight forward, head thrust low, haunches high, sharply raised hackles along spine and cheeks. Darken russet fur into rich burnt chestnut with copper sunlit tips. Smaller rounded mouse ears swept back with a nick, long whiskers, dark nose, a distinctive nearly black angular band of fur around its narrow, fierce golden amber eye with tiny black pupil and heavy sloping brow. A clear open-mouthed snarl with two striking long, sharp ivory chisel-like upper incisors. Clearly still a fantasy rodent. Its raised tail still ends in one prominent teal leaf, now dramatically saw-toothed with a sharp hooked tip curving forward over the rump like a briar. Strong readable silhouette for a dangerous small enemy. No gore, no armor, no text, no humans, no additional creatures, no borders.

</details>


The built-in image generator then used `dormouse-v2.png` as its source for
`dormouse-v3.png`, now registered as `bellfruit-dormouse-v3.png`.

<details>
<summary>Third portrait edit prompt</summary>

> Use case: precise-object-edit. Make a closely matched new revision of this original fantasy game monster portrait. It should tell a wordless story at a glance: the fierce leaf-tailed dormouse has just bitten into a golden bellfruit that contains corrupted aether, and now the same corruption is growing through the mouse. Keep the same picture composition, exquisite detailed pixel painting technique, daylight, bright magical golden orchard background, ledge, fully visible side profile, low aggressive right-facing snarl, reddish chestnut fur, amber slitted eye, bared ivory teeth, and recognizable hooked teal leaf tail. Push the danger one step further, still an animal. Only change the following details:
> 1. Make the fallen bell-shaped fruit directly under the mouth a little larger with a very obvious ragged crescent bite missing on the upper left facing the fangs, exposing a rich dark-purple liquid core. A vivid luminous MAGENTA fork-shaped branching vein splits the golden rind from the bite. Thick glossy purple juice with a sharp pink glint oozes down onto the moss. Other fruit in the tree stay golden.
> 2. A small drop of the SAME purple juice hangs visibly from a white incisor. Dark indigo branching thorn-like growth traces a crooked fork across the near cheek from the corner of the mouth through the fur toward the ear, sharp glowing magenta ONLY along the actively growing tips. A small pair of swept-back, bifurcated, woody dark violet thorns breaks the silhouette of the raised hackles behind the ear. Keep the fierce eye readable and gold.
> 3. Carry the signature fork into the existing tail: its outer hooked tip splits into two dark violet razor points with bright pink edges, like the fruit's vein. Keep the base and most of the leaf teal green.
> Make the connection between bitten fruit, fangs and forked thorns unmistakable, restrained and beautiful, fine crisp pixels and rich colour. No other changes, no magical beam, no clouds or aura, no gore, no extra animals, no text or panels.

</details>
