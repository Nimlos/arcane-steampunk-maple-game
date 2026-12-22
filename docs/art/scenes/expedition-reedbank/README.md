# Reedbank Trail

[Scene](scene.json) · [Light and colour](../../targets/reedbank-trail-atmosphere-v1.png) ·
[Panorama](../../targets/reedbank-trail-panorama-v1.png) ·
[Playtest](../../../production/caelbridge-expedition/playtest.md)

Run `make reedbank` for the level-zero start or reach the pier by ferry
from Central Station. Press V to compare the original layout. Only the
[five shelves and continuous floor](../../../../data/routes/caelbridge/reedbank.json)
take landings. The camera follows the traveller horizontally across 2,560 px.
The HUD covers rows 306–359.

## Check the walk

| Camera X | Look for |
| --- | --- |
| 0 | Willow flowers frame the pier posts. The two dark shells read against pale water. Keep x416–448 open between the patrols. |
| 320 | From the second patrol the first jump leads to x736–863 at y224. |
| 640 | The second landing at x896–1023, y176 leads to the grotto roof. |
| 960 | The summit at x1056–1279, y128 stays unmarked. The bridge at x1392 runs beneath the fourth shelf at x1312–1471, y176. |
| 1280 | On the last shelf at x1504–1615, y224, check the third Dewclaw before dropping down. |
| 1600 | Approach from the orchard. The entire eastern patrol fits between the last bank and the willow. |
| 1920 | The great willow meets the floor at x2480. The plate at x2512 leads to Bellfruit Orchard. |

## Layer notes

The sky and sun shafts stay still. The distant wetland moves at 8%,
leaving 6 px of spare width on the right. The lake and violet current
start at (0,100) and move together at 16%. Each repeats after 16 frames
of 125 ms. The sunlit shallows move at 40% and the two small reed islands
at 50%. The islands drift behind the ledges and have no collision.

The remaining layers move with the ground. The willow at (2288,44) shares
the landing's 2× animation. Three damselflies hover over the water on
staggered 4.8-second loops. Drops fall two seconds apart from the bells at
(48,99), (125,53) and (2340,84). Each bell sits at (24,20) in its strip.
Behind the turf, a pulse rises from the grotto bloom at (1079,194) every
four seconds. The glow is scenery. The full scene repeats after 24 seconds.

Three reed clusters sway on separate phases
of a four-second loop. The waterfall at (1340,282) repeats eight frames
of 125 ms below the deck. The trail is the last layer, with the bright
walking line at y272. The game places the actors and exit markers on top.

The motion review adds the scale traveller at (64,216), three patrol poses
at the map spawns and the Lantern Moth hovering at (880,44) with 75% scroll.
These comparison layers stay out of the playable scene. The
[route replay](../../../../internal/expedition/testdata/reedbank.json)
checks the actual traveller and monsters on both paths.
