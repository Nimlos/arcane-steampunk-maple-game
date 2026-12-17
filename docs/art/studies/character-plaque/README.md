# Character 03 · Selected item

![Selected item plaque](plaque.png)

Draw the 146 × 24 plaque at (105, 283) on the 640 × 360 screen at native
size. The stepped corners are transparent. Centre the live item name at
(178, 295.5). The plain 112 × 14 text area begins at local (17, 5), or
(122, 288) on screen. Keep the name and its shadow within that area.

The [equipment frame review](../../../production/character/review/character-120-slot-frames.html)
informs these local study colours. The enamel uses #15122A with #271D3C
end caps. The rim uses #17132B shadow, #402941 plum, #935744 bronze and
#D89845 brass. The diamond studs catch #FFDA87 gold and #FFF1D2 ivory.

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-plaque/plaque.lua
```
