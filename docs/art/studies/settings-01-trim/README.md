# Settings 01 · Brass fittings

Original project artwork for [#201](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/201).
[trim.lua](trim.lua) draws every pixel with Pixelaite. The approved Settings
study supplied the visual direction. No borrowed pixels, fonts or legends
are embedded. Only the Settings B roles shade, light, gold, text and muted
are used. The enamel and live labels belong to the compositor.

## S11 slice map

One static 256 × 128 frame at (0,0), tagged Static with a nominal duration
of 1000 ms. Hold indefinitely. Every slice uses its top-left pixel as pivot.
Coordinates below are x, y, width, height. Tiles start with the first source
pixel at the left or top of the gap. Crop the last repetition to fit.

| Part | Source rectangles in order | Placement |
|---|---|---|
| Top left, top right | (0,0,12,12) (16,0,12,12) | Fixed |
| Bottom left, bottom right | (32,0,12,12) (48,0,12,12) | Fixed |
| Top, bottom | (64,0,8,4) (80,0,8,4) | Repeat horizontally |
| Left, right | (96,0,4,8) (112,0,4,8) | Repeat vertically |
| Star, diamond, tab glint | (0,32,7,7) (16,32,7,7) (32,32,7,7) | Stationary, centre at local (3,3) |
| Tab separator | (48,32,1,15) | Fixed |
| Title rule, tab underline | (64,32,8,1) (80,32,8,1) | Repeat horizontally |
| Keycap left, middle, right | (96,32,4,16) (112,32,8,16) (128,32,4,16) | Repeat middle horizontally |
| Choice left, right | (144,32,4,7) (160,32,4,7) | Fixed |
| Shoulder left, right | (0,64,26,16) (32,64,26,16) | At (10,4) and (609,4) |
| Footer left, middle, right | (0,96,20,32) (32,96,8,32) (48,96,20,32) | Repeat middle horizontally |

## Native joins

Align the four corners to the panel bounds. The outer radius is 11 px.
The inner radius of 9 px plus its 3 px inset sets the 12 px cut.
Each 4 px rail contains two 1 px rules with a transparent gap.
Keep content 14 px inside each edge to clear the stars at x + 9 and
x + width − 9, y 44 and 304. The smallest bare frame is 24 × 24.

| Panel origin | Width × height | Horizontal gap | Vertical gap |
|---|---|---|---|
| (4,34) | 129 × 280 | 13 tiles + 1 px | 32 tiles |
| (138,34) | 214 × 280 | 23 tiles + 6 px | 32 tiles |
| (357,34) | 279 × 280 | 31 tiles + 7 px | 32 tiles |

Centre a diamond over each title rule at (68,76) and (244,76).
Reserve 6 px horizontally and 2 px vertically inside shoulder plates.
A 22 px keycap takes 14 px of middle and allows 16 px of lettering
with 3 px side insets. Keep ink between local rows 2 and 13.

Place the footer at (4,323), then repeat the middle 74 times from (24,323)
to meet the right cap at (616,323). Allow 14 px side and 4 px vertical
insets for prompts. Each cap has its own upper-left catches. Preserve the
native handedness of the curls and shoulders.

## Comparison at 1×

[View the assembled cabinet at the three native widths](../../../production/settings/review/settings-01-assembly.html).


![Trim atlas at native scale](trim.png)

![Approved Settings 01 study with historical prompts](../../targets/settings-01-interface-v1.png)

The three native panel joins were checked over enamel at 640 × 360.
The outer and inset rules meet at the cuts without a step. Both footer rails run
continuously into the curls. The 24 rectangles are disjoint and contain
all 836 opaque pixels. The remaining 31,932 pixels are transparent.

Regenerate from a worktree under `.worktrees/`.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/settings-01-trim/trim.lua
sha256sum docs/art/studies/settings-01-trim/trim.png
```

PNG SHA-256 `daa9aea2a194c4e7b507d05777bea9a473659cabe2cc7c4a4d49e88a654aaba7`.
