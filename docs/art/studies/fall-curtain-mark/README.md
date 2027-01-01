# Behind the Falls freight barge

[Concept 01](../../targets/fall-curtain-v1.png) places this barge in the
opening between the two falls. Move the entire 228 × 100 transparent study
together behind the near shelves. The freight deck at local y49 has no
collision. Keep the two glass returns visible below it.

The valve centre is (118, 79). The left and right mana pools catch light
around (73, 84) and (163, 84). The liquid and glints in this still are fixed
to the hull. The scene controls travel and spray.

Render from the worktree root with the main checkout’s Pixelaite and Python.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/fall-curtain-mark/mark.lua
```
