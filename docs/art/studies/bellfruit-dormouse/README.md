# Leaf-tailed Dormouse · Bellfruit Orchard

[Pixelaite study](dormouse.lua) and [transparent strip](dormouse.png)
for the two orchard foragers. The owner approved the [third visual concept](../../targets/bellfruit-dormouse-v3.png)
on 20 December 2026. The dormice eat bellfruit containing corrupted aether.
The sprite and prop strips remain studies. The pinned ears, gold eye and exposed incisors carry
over from [draft 02](../../../production/caelbridge-creatures/dormouse-v2.png).
A dark fork climbs the cheek, breaks through the hackles and splits the
tip of the teal leaf. The growth stays inside the existing contact area.

## Fallen bellfruit

The [prop study](bellfruit.lua) draws three independent 16 × 16 cells
in a [single strip](bellfruit.png). The ripe fruit has a scalloped gold
rind. The tainted fruit shows a fork in the skin. A missing bite in the
last fruit exposes a pool of violet liquid. The lower path in the review
places them at screen centres 117, 342 and 198 respectively. Row 14 rests
on y255. These are visual clues only. There is no feeding or damage event.

Both strips reserve `coat_l` for the fork tips. The [offline review](../../../production/caelbridge-creatures/)
can preview a magenta edge there. Turn that option off to see the current
world palette. This treatment is a colour proposal for review only.

## Playback

The 2048×64 strip contains 32 cells of 64×64. Every pose fits within
x22–41 and y40–55 inclusive. The anchor is (32,56) with paws on row 55.
Frame numbers below start at one. Use the same ranges and 60 Hz clock as
the [ordinary Dewclaw](../glasswater-ordinary-Dewclaw/).

| Tag prefix | `_left` frames | `_right` frames | Ticks per pose | Gesture |
| --- | --- | --- | --- | --- |
| `idle` | 1 | 17 | 24 | Hold a low snarl. |
| `patrol` | 2–9 | 18–25 | 2 each | Loop eight poses of a trotting stride. |
| `turn` | 10 | 26 | 30 | Raise the muzzle and open the jaw as the animal turns. |
| `hurt` | 11–13 | 27–29 | 4, 4, 4 | Close the eye, flatten the tail, brace, then return to idle. |
| `defeat` | 14–16 | 30–32 | 4, 8, 30 | Flinch, settle, then hold the darkened leaf until respawn. |

The host moves the animal one pixel per patrol pose. At 30 px/s that takes
two ticks. Pursuit uses the same drawings at one tick per pose for 60 px/s.
The leaf tip follows the hips one pose later. During recoil the host supplies
the shove. Each clip rounds cumulative tick boundaries to integer milliseconds
for the gallery.

## Checks

Rendered twice with the art runner and compared the PNG bytes. Checked the
bounds of all 32 cells, then compared the ten tag ranges and every frame
duration with the Dewclaw strip. Inspected each tag with `motion` at 1× and 4×
using `--floor 56` and signed travel of one pixel per patrol pose.

After applying leftward travel, the two planted paws cover x25–27 and x31–33
through poses 1–4. The next pair lands four pixels farther left for poses 5–8.
Rightward travel holds x30–32 and x36–38 before the four-pixel transfer.
The free paws overlap the planted legs briefly as they pass. The timing check
assumes a flat floor and steady movement. The turn is a single warning pose
and the leaf loses its visible vein when flattened.
