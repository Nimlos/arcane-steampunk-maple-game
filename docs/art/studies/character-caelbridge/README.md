# Caelbridge · Flower walk

![View from the arrival dial](caelbridge.png)

Place this opaque 232 × 232 study at (57, 54) in the 640 × 360 menu.
The paired glass rotundas flank the canal bridge. Two sails and their
reflections mark the open channel under the evening sky.

[Pixelaite source](caelbridge.lua) draws the evening sky, canal districts,
water and sails, quay, brass railing, flower walk and arrival dial in that
order. Colours and deterministic decoration are local to the study.

The dial centre is (122, 216) locally. The guard touches down at (89, 220)
and (157, 216). Draw the contact shadows, character and menu over the scene.

Render from the worktree root with

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-caelbridge/caelbridge.lua
```
