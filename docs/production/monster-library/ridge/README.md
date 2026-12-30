# Above the violet grove

The first five studies fill the openings in the violet foothills, cape
and inlets. The last five explore the suspended uplands. The uplands
still have room for one ordinary form alongside these five and Slingray.
This brings the proposed continent roster to 37 of 102 forms.

Pick **Play all ten** for a 45-second tour. **Try dodge** accepts Space or
the button during the 700 ms warning and commitment. Levels, rewards,
placement and real collision remain open. No bosses appear in this set.

## Watch the families

For each variant, choose **Compare tells** from the clip menu. The earlier
form stands on the left. The new form stands on the right and plays its
own sound. The comparison holds both feet on the same baseline and omits
travel and projectiles. Switch to **Full fight** for the route and response.

| Route | Earlier form | New form | Change to spot |
| --- | --- | --- | --- |
| Windward cape | Vanehoof | Silk Vanehoof | A pale loop reaches forward while the feet stay planted. |
| Glacial inlets | Mudspring | Rime Mudspring | Full white cheeks warn of a shot. Flat cheeks warn of a leap. |
| Suspended uplands | Pennantback | Terrace Pennantback | The split fan rises before a stamp. |
| Suspended uplands | Podskip | Crag Podskip | The tail braces against rock to launch a kick. |
| Suspended uplands | Sodwheel | Scree Sodwheel | A reversing cutter feeds a raised gravel chute. |

## New families

| Route | Form | Watch for |
| --- | --- | --- |
| Violet foothills | Beadjack | A glass belly fills before a single bead flies out. |
| Violet foothills | Puffmantle | Pink gills spread before spores roll out at ankle height. |
| Violet foothills | Duskfan | A broad wing hides the climbing drops. Move under the branch. |
| Suspended uplands | Belltusk | A lowered fringe opens the route over its back. |
| Suspended uplands | Tetherkite | A falling weight signals a cable sweep beneath the high step. |

## Build the private studies

The [roster](roster.json) uses the [shore](../shore/) distances and the
[frontier](../frontier/) pose clock. The study host moves the bodies and
draws terrain effects. Each painting references the matching Pixelaite
pose and the Boughkeeper painting through the built-in image generator.
The [audio reference](../../../audio/README.md#monster-weight) sets the
level for two mono attack takes. Each uses original synthesis and textures
from [Kenney](../../../../tools/audio/combat/foley/README.md). Movement
and reactions reuse existing cues. Check overlap in a crowd before use.

Run from the worktree root after rendering changed Lua studies.

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
viewer=docs/production/monster-library/frontier
python3 "$viewer/render.py" --ridge
../../.venv/bin/python "$viewer/review.py" --ridge > /tmp/ridge-ten.html
tools/art/review monsters --check
```
