# World atlas terrain

![The western sound, northern ice basins, terraced interior and eastern sea](continent.png)

The [continent study](../../../production/world-map/continent.md) and
[regional plan](../../../production/world-map/regions.md) guide this
north-up Pixelaite drawing. Follow the glacial river through the waterfall
forest into the reed delta. Beyond the terraces, the ochre gullies drain
toward the inland sea. Violet woods grow below the suspended rocks.

Use the entire opaque 468 × 268 plate. Project each point from the
1536 × 1024 planning map to local coordinates with
`(x * 468 / 1536, y * 268 / 1024)`. Caelbridge occupies the wooded lip
at (121, 123) opposite Glasswater Landing at (125, 127). Draw locations,
routes, selection and labels separately. The small coves, streams and ridge
profiles are illustrative at this scale.

The editable source uses local study colours and a fixed seed. Render
from a worktree under `.worktrees/` with

```sh
root=$(realpath ../..)
PIXELAITE_PX="$root/tools/pixelaite/px/px.lua" \
  "$root/.venv/bin/python" "$root/tools/art/art.py" --root "$PWD" \
  study docs/art/studies/map-continent/continent.lua
```
