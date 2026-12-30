# The moving snow line

Compare [the scene](scene.json) at camera x 640 with the [approved painting](../../targets/snow-line-v1.png). The 3,200 px route uses 119 placements of 14 drawings across five 640 × 360 views.

| Camera x | Outbound and return landmarks |
| --- | --- |
| 0 | A grassy saddle opens beneath the blade tip. The left bank of the pool holds a fan of ice. |
| 640 | The blade starts at (222, 17). Dawn shows through the eye at (425, 87). The flower beds narrow to grass tips at x160 and x470. |
| 1280 | Two flat stone lookouts flank a 192 px snow gap. The blade points back over the wider lookout. |
| 1920 | Two small flower clusters mark the short tongue between snowfields. |
| 2560 | A tall fan of ice rises behind the continuous turf at the turn. |

The [map](../../../production/world-map/hunts.json) puts the tread at y256, row 14 of the crevasse, two pixels below the [brief](../../../production/snow-line/brief.md). Both lookouts rise 64 px to y192. The left spans x1328–1520 and the right x1712–1872.

Dawn and the lake hold still behind the pan. The peaks scroll at 14%, the blade and its shards at 45%, the shore at 70% and the pool at 80%. The banks, lookouts, icicles and ice fans inside the crack follow the ground.

Lake reflections cycle through 12 frames at 250 ms each. Flowers, glints on water and rings beneath the icicles cycle through 12 frames at 200 ms each. The combined loop repeats after 12 seconds. The blade holds a painted highlight. Turn-triggered petals await encounter work.

During review, pan back from the tall fan and check whether each grass tip signals the turn before the next flower bed comes into view.
