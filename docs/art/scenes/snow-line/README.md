# The moving snow line

Compare [the scene](scene.json) at camera x 640 with the [approved painting](../../targets/snow-line-v1.png). The 3,200 px route uses 128 placements of 18 drawings across five 640 × 360 views.

| Camera x | Outbound and return landmarks |
| --- | --- |
| 0 | A grassy saddle opens beneath the blade tip. The left bank of the pool holds a fan of ice. |
| 640 | The blade starts at (222, 17). Dawn shows through the eye at (425, 87). The flower beds narrow to grass tips at x160 and x470. |
| 1280 | Two flat stone lookouts flank a 192 px snow gap. The blade points back over the wider lookout. |
| 1920 | Two small flower clusters mark the short tongue between snowfields. |
| 2560 | A tall fan of ice rises behind the continuous turf at the turn. |

The [map](../../../production/world-map/hunts.json) puts the tread at y256, row 14 of the crevasse, two pixels below the [brief](../../../production/snow-line/brief.md). Both lookouts rise 64 px to y192. The left spans x1328–1520 and the right x1712–1872.

Dawn and the lake hold still behind the pan. The peaks scroll at 14%, the blade and its shards at 45%, the shore at 70% and the pool at 80%. The banks, lookouts, icicles and ice fans inside the crack follow the ground.

High clouds drift 68 px right over 12 seconds at 9% parallax, fading before they reset. Every six seconds a glint traces the blade for 2.49 seconds, dimming at both notches. Lake reflections cycle through 12 frames at 250 ms each. Flowers and water sparkles run at 200 ms per frame. Six drops share the 2.4 second cycles of their rings, touching down on frame one.

On screens two and four, wind lifts petals at each grass tip once every four seconds. The 12 frames play at 240% speed for half a second, fading at release and dispersal. The gusts run on a timer while encounters remain deferred. The full scene repeats every 12 seconds.

During review, pan back from the tall fan and check whether each grass tip signals the turn before the next flower bed comes into view.
