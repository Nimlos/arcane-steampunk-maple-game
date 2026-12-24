# World atlas studies

## Current review

Open the [continent drawing](continent.html) or the [original PNG](continent-01.png).
The [terrain brief](continent.md) explains the scale and records the image
prompts. The owner wants room for many settlements and hunts. Keep the
terrain clear while reviewing the outline and relative size of the regions.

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
