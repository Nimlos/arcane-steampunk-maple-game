# Wind Score

Five open bamboo flutes for [Wind Score](../../../production/wind-score/brief.md).
The [painting](../../../production/wind-score/concept-01.png) guides the angled
cuts, brass rings and paired lashings. The 362 × 239 transparent study extends
the palette locally. Align its lower edge to the ground at y256.

| Flute | Mouth centre | Pennant tie centre |
| --- | --- | --- |
| 1 | 26, 135 | 40, 110 |
| 2 | 103, 110 | 117, 85 |
| 3 | 180, 85 | 194, 60 |
| 4 | 257, 60 | 271, 35 |
| 5 | 334, 35 | 348, 10 |

Coordinates are local. Hold the pipes and posts fixed. Fly each pennant
from an eight-pixel hoist behind the brass post. Layer the braces in front.

```sh
PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" ../../.venv/bin/python tools/art/art.py study docs/art/studies/wind-score-mark/mark.lua
```
