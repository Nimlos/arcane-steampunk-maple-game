# The river, basin, canyon and inland shore

Three private field guides add 30 studies to the previous 37. Each set has
five new species or machine families and five variants. Nine forms are
machines. Snow Duskfan and Bargewake are the two Tough encounters. All
other new forms are Ordinary.

| Field guide | Route | What to try |
| --- | --- | --- |
| [Fruit on the current](../orchard/roster.json) | N07, N12, N04 | Jump a seed, cross a cider press and read an upstream wake. |
| [From ice to ochre](../thaw/roster.json) | N04, N06 | Compare two wing shapes, then spot the last safe step before the ice splits. |
| [The old waterline](../strand/roster.json) | N06, N10 | Follow the flood line down to the clam beds and the drowned causeway. |

The plan now covers the opening regions, suspended uplands, riverwoods,
ice basins and ochre canyons. Two openings remain in the inland sea.
The other 33 are on the basalt shore, storm headlands, fog peninsulas
and optional reef route. This is a count of candidate forms. The host
does not assign levels or stock any hunting ground.

## Review a family

Use **Play all ten** for a 45-second overview. Select **Compare tells**
on a variant to see both attacks with the same facing, clock and anchors.
The original stands on the left. Only the variant plays sound. Look for an
observable reason to react differently before the strike at 700 ms.
**Try dodge** uses Space during the warning. Responses and contact are
scripted for review. Actual collision, stats, placement and rewards remain
open.

| Family | Earlier warning | New warning | Response |
| --- | --- | --- | --- |
| Glintfin | Coiling tail | Fruit lure tips down | Put a post in the path of the seed. |
| Poolcurl | Raised whip | Two kernels draw together | Leave the ring of seeds. |
| Sluicebell | Grate closes | Vents seal over twin pipes | Get above the flush. |
| Wrackpaw | Kelp ribbon coils | Fruit bundle tucks in | Back out of the landing. |
| Belltusk | Tusks scrape upward | Snowy fringe drops | Jump the plough. |
| Beadjack | Pipette retracts | Pipette points into ice | Leap to the higher step. |
| Duskfan | Wings open | Wings wrap inward | Clear the landing. |
| Tuftshot | Seed head bends | Disc turns edge on | Jump the low shot. |
| Podskip | Cheeks load | Tail brushes sand | Leave the dust fan. |
| Siltstilt | Rake opens | Pressure valve rises | Break the stream against the pier. |
| Vanehoof | Tail goes taut | Tail points up | Leave the loose shelf. |
| Puffmantle | Gills open | Cap tips sideways | Use a rock as cover. |
| Sodwheel | Blade dips | Iron shoe rises | Vault the drum. |
| Keelwing | Bill points down | Bill lifts a shell | Shelter behind the post. |
| Tidecomb | Long teeth rise | Short teeth fold | Jump the moving rake. |

## Reproduce the studies

The [shared viewer](../frontier/) reads each roster. A stage names a tag
in the [terrain strip](../../../art/studies/current-routes/routes.lua).
The host draws movement, water, cover, trails and projectiles. Muzzle
offsets measure forward and up from the monster anchor. Delay is the
time from release to the Traveller's position in milliseconds. Art uses
Pixelaite. Each separate painting uses the built-in image generator and
the study pose with the Boughkeeper painting as style reference.

Each attack has two 1.2 s mono takes with the same release. The renderer
uses the [preferred mix](../../../audio/README.md#monster-weight), a
−7 dBFS peak ceiling, original synthesis and textures from the
[CC0 recordings](../../../../tools/audio/combat/foley/README.md).
The viewer reuses movement and reactions from earlier studies. The
release plays on a miss. Only a hit triggers the Traveller's damage cue.
Check masking with several enemies and actual speakers before integration.

From the worktree root, after rendering the Lua studies, run the following.

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
viewer=docs/production/monster-library/frontier
for batch in orchard thaw strand; do
  python3 "$viewer/render.py" "--$batch"
  ../../.venv/bin/python "$viewer/review.py" "--$batch" > "/tmp/$batch-ten.html"
done
tools/art/review monsters --check
```
