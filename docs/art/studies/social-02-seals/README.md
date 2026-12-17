# Social 02 · Roster seals

![Eight enamel crests, two privacy states and five tab pins](seals.png)

Study for [Social 02](../../../ui/previews/social-02.html). The proposed local
colours pair Character brass with saturated enamel. Each crest has a distinct
ivory emblem so the colour carries no presence or availability information.

Crop at (24 × index, 0) in the transparent 360 × 24 strip. Draw the 24 × 24
cell at native scale centred on (12, 12). Keep names and focus separate.

| Index | Symbol |
| --- | --- |
| 0–3 | Starling star, Oaklight oak, Copperfin fish, Hearth flame |
| 4–7 | Skyglass diamond, Evensong notes, Canary bird, Greywake sail |
| 8 | Blank steel shield for an anonymous entry |
| 9 | Barred shield for a blocked account |
| 10–14 | Friends heart, Party group, Party Finder lens, Guild banner, Blocked sign |

Render from the worktree root.

```sh
PIXELAITE_PX=$(realpath ../../tools/pixelaite/px/px.lua) ../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/social-02-seals/seals.lua
```
