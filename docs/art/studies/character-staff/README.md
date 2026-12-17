# Liora with the Aether Staff

![Staff stance](staff.png)

The [guard](../character-guard/) supplies Liora’s outfit and face. The
[approved pose](../../../production/character/review/character-120-assembled.html)
guides the taller stance, raised cape, bent near arm and long diagonal staff.
Colours stay local to the study.

Place the transparent still at (72, 76) in the 640 × 360 menu. The Lua draws
in menu coordinates. [Layer order and anchors](staff.json) use local pixel
centres measured right and down from the top left. The soles meet the terrace
at (146, 274) and (214, 270).

The shaft runs through both fists, at (179, 158) and (211, 177). Hide the
gloves to inspect the continuous wrapping beneath them. For the later idle,
move both gloves, staff and crystal together about the upper grip. Keep the
far wrist connected and the feet planted. Check clearance around the blue
crystal at (109, 116) and the brass end at (255, 203) with slot labels visible.

Render from the worktree root.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/character-staff/staff.lua
```
