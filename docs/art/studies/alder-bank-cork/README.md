# Alder Bank cork

[Concept 01](../../../production/alder-bank/concept-01.png) gives the float
its open brass eye and single sloping ivory stripe. Small chips expose the
cork underneath. The amber and cream ramps are local to this study.

![Cork float](cork.png)

Place this 48 × 52 px still behind the crest with local (24, 48) on the
waterline. Cover the submerged rows as the five placements bob. The
[scene](../../scenes/alder-bank/scene.json) controls their motion.

Rebuild from the worktree root with

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" \
  ../../.venv/bin/python tools/art/art.py study docs/art/studies/alder-bank-cork/cork.lua
```
