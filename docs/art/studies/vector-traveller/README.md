# The Traveller in vector · archived study

**Closed on 1 January 2027. Do not implement or merge.** The owner
rejected the vector direction after reviewing both experiments. The
[existing pixel Traveller](../traveller-refinish/) and pixel environments
remain in use. These drawings are historical references only. They are
ineligible as production targets.

## One pose, three treatments

| Direct Lua export | Selective redraw | Six hand-drawn assets |
| --- | --- | --- |
| [![Square facial features beside a smooth mantle](direct.svg)](direct.svg) | [![Curved profile and simplified boots](selective.svg)](selective.svg) | [![Hand-drawn Traveller with a swept ponytail and split mantle](assembled.svg)](assembled.svg) |

All three views use the same facing, foot anchor and first idle pose.
Open a drawing to inspect it at full size.

## What we learned

The [first experiment](../../../../spikes/lua-vector/) replayed Lua drawing
commands as SVG paths in Bellfruit Orchard and Hollow Sluice. Scene
placement and pose timing transferred well. The tree bark, sluice masonry
and Traveller's face relied on individual pixels. Exporting those marks
preserved the pixel pattern. Replacing selected marks with curves changed
the texture and expression.

The [second experiment](../../../../spikes/lua-vector/traveller/) tested
whether the result would improve if an art director divided the character
among six artists. Each drew one part by hand. The resulting figure
preserved the silhouette and floor contact, but the owner declined
the redraw. This pass covered one standing pose.

The archive preserves the editable artwork, the comparison tools and the
[measurements](../../../../spikes/lua-vector/README.md#evidence). Neither
experiment changed the game renderer or the art lock.
