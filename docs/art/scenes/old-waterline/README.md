# The old waterline

The [native layout](scene.json) is shared by the scene viewer, the
[walk](../../../production/old-waterline/walk.json) and the isolated
[game export](../../../production/old-waterline/export.py). Compare
the opening view with the [approved painting](../../targets/old-waterline-v1.png).
The [production brief](../../../production/old-waterline/brief.md#walkable-assembly--01)
records movement, proposed patrols and review questions.

## Pier route

The 13 landings include the three original loading stages and ten decks
from [Shipyard Shelves](../../studies/shipyard-shelves-gantry/gantry.png).
The scene uses 29 drawings in 129 placements.

From under the chain, jump to the lone deck before the gauge. Cross the
short rise beside the sail and drop back to the bank before the loading
stages. Beyond the beacon the long pier reaches y128. Follow its two
upper decks at the same height toward the willow. On the return, try the climb from
the last low deck or follow the shells along the uninterrupted bank.

## Layer order

| Group | Sources and placement |
| --- | --- |
| Sky | Fixed blue and peach sky. Crescent, clouds and hills move at 3%, 12% and 17% of camera travel. |
| Lake | The adapted Glasswater surface begins at y154. Eight island placements move at 30%. Reflected light stays aligned with the sunset. |
| Landmarks | The ruler and ripple share 78% scroll. The skiff slides out before the middle view at 69%. The beacon enters after it at 62%. |
| Bank | The posts, rings, chain, decks and willow share player depth. Continuous meadow, swaying lupines and two shell profiles sit behind the grass and gravel. Feet meet row 8 of the gravel. |
| Close shore | The adapted bank, boulders, shore ripples and ivy repeat along the walk. Near stones move at 106%. The adapted bough frames the entrance at 112%. |

Each new study lives in a separate `docs/art/studies/old-waterline-*`
folder with Lua, a native PNG and instructions. The unchanged Fern Pools
pieces are grass, boulder, stone, ring and glitter. The other four adapted
pieces are the lake surface, bank, current and bough. Review each at its
authored position before changing source art.

The lake, shore current and expanding ring cycle every 3 s. Flowers and
glitter take 2.4 s. The full composition repeats after 12 s. Keep the
per-placement offsets for staggered motion. The exporter maps both strip
rates onto the existing twelve-frame game clip and scales offsets with
playback speed.

## Reproduce the review

From the checkout or worktree root, use the shared art environment.
The first command below picks the checkout that owns the submodule.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/hunts.py --walk "$out" old-waterline
"$main/.venv/bin/python" tools/art/scene.py docs/art/scenes/old-waterline/scene.json --html "$out/scene.html" --png "$out/home.png"
"$main/.venv/bin/python" docs/production/old-waterline/export.py "$out/native"
```

Open `old-waterline-walk.html` for the guided round trip, manual jumps,
optional ledge guides and roster study. Open `scene.html` for layer
visibility and animation controls. The exporter writes `game.json` and
`old-waterline.json` to an empty external folder and runs the Go scene
and movement checks against the checkout's PNGs. The room has no exits
or encounters. Its art and the reference painting stay outside the game build.
