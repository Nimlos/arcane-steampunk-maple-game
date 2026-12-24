# World atlas studies

## Caelbridge and Glasswater

[See three possible sites](caelbridge-sites.html) in the western wetlands
or open the [side-by-side comparison](caelbridge-sites.html#compare).
The [placement brief](caelbridge-sites.md) recommends B. The owner has
yet to choose a site. Keep this study separate from the approved regions.

Use **Banks** to inspect the two shores, **Continent** to see where they
sit, and **Art references** to compare the established views. Select a
painting to enlarge it. Use the arrows to switch paintings. **Copy link**
shares the selected site and map scale. **Copy brief** prepares a prompt
for one possible site.

Export the standalone page from this folder using standard Python 3.

```sh
python3 review.py --sites > /tmp/caelbridge-sites.html
```

Check the six markers against the coordinates in the brief, the three
paintings, the full map and both art references. Use the initial view at
1440 × 930 as the PNG cover. Publish under `caelbridge-sites` on the
[private site](../art-previews.md). Keep the field guide intact.

## Natural regions

Open the [interactive field guide](regions.html) locally. The owner
approved the [15-region layout](regions.md#review-record) on 24 December
2026. The [brief](regions.md) explains how to start a local design.
Choose a landscape on the painting or in the index. Use **Zoom to region**
for a closer look, **Fit** for the whole map and **Terrain only** to hide
the overlay. **Copy link** shares a region and **Copy agent brief** prepares
a prompt for the next design session. Escape returns to the list.

To export a standalone page for the [private site](../art-previews.md),
run this in the current folder using standard Python 3.

```sh
python3 review.py --regions > /tmp/continent-regions.html
```

Open the export at 1440 × 930 and capture the overview as the PNG cover.
Check the phone layout, the edges and labels, selection from the map and
list, a shared link, and the text of a copied brief. Publish the working
reference under `continent-field-guide` in the library. Keep the approved
`continent-regions.1` review and the terrain review intact. To reproduce
the original regional review, run the exporter at commit `dc258d9`.

## Continent scale

Open the [continent drawing](continent.html) or the [original PNG](continent-01.png).
The owner accepted the [scale of terrain study 01](continent.md) on
24 December 2026. Use it as the reference for regional sketches. Keep
routes, new names and settlement locations open.

Use the mouse wheel, pinch or + and − to zoom. Drag or use arrow keys to
pan. Use **Fill** to cover the screen or press 0 to see the whole
continent. **Copy view** shares a focus
within the published drawing. **Save PNG** downloads the untouched image.

For the [private site](../art-previews.md), run this command in this
folder with standard Python 3 and use `continent-01.png` as the cover.

```sh
python3 review.py --continent > /tmp/continent-01-review.html
```

## Earlier route studies

Open [Three journeys inland](compare.html) locally. Switch between a ferry
coast, two trails and a river valley. **First chart** shows one possible
view of known settlements and transport before exploring. Choose **To camp** to trace the walk
from the far bank. On B, **Next path** cycles through four approaches.
**Homeward** shows an example trip after discovering the stops. On a
phone, use **Enlarge map** to scroll or choose any place from the list.

Read the [investigation](research.md) for the sources, design principles,
decision order, audio proposal and paper checks. The proposals and their
place IDs remain examples. Preserve the
[original draft](brief.md) and its unqualified codes as a separate review.

## Prepare a private comparison

The local page links to Markdown. The [private studio site](../art-previews.md)
needs a single HTML file and a matching PNG cover. From this folder, use
Python 3 with `markdown-it-py` (tested with 3.0.0) for the export only.

```sh
python3 review.py > /tmp/world-journeys.html
```

Open the export in Chromium at 1450 × 975. Capture the initial screen as
the cover. Check the three profiles, the journey counts (1, 4, 1),
both directions, the selected place and its prompt. Verify the research
tables at phone width and the source links. Publish the comparison under
`world-journeys` and preserve the original sketch's separate revision.
