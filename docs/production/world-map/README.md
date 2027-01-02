# World atlas studies

[Walk the connected world](playable.md) from Central Station or a chosen
settlement. The game uses these studies to connect grey rooms and
finished locations.

## Towns, cities and job families

[Browse the settlement study](settlements.html#all) or read the
[roster and placement brief](../settlements/brief.md). Select a family to
trace a route from Caelbridge to its approved home for levels 30 and 70.
The level 120 advancement takes place in the frontier. Select any pin for the local
landmark, neighbours and sound proposal. The game uses the working names
[Keelward](../keelward/brief.md#first-playable-street) at `city-n03` and
[Veyra](../veyra/brief.md#first-playable-street) at `city-n07`, including
on their trade roads. Other proposed names stay in the review. The game
keeps its existing room IDs.

From this directory, export and check with the project Python environment.

```sh
python3 review.py --settlements > /tmp/settlement-jobs.html
python3 check_settlements.py /tmp/settlement-jobs.html
```

## Where to hunt

For a new hunting ground, look up the
[15 regional ranges](levels.md#ordinary-hunts-and-risky-crossings).
For Caelbridge and Glasswater, see the
[Reed delta guide](../reed-delta/README.md) for individual grounds,
level coverage and a starting prompt.

Use [overlapping hunting ranges](levels.md#review-record) and a full-game
cap of 200. The [approved routes](levels.md#two-mainland-routes-and-an-optional-reef)
lead to Storm headlands and Fog peninsulas, with Reef shallows as
an optional third destination. [Open the atlas](levels.html#wide-180-all),
change the hunter level or select a place. Green marks a region with
an ordinary hunt. Gold shows a smaller hunt beyond danger when the
ordinary range does not fit.
Use **Level chart** to see all ranges at once and **Routes** to check
the proposed links. Choose **Storm**, **Fog** or **Reef** for numbered
stops from Caelbridge. The [Reef ferry](levels.html#south-150-all-roads)
runs from the Basalt shore. The dotted line shows the regional connection.
Dock sites remain open.
**Copy link** keeps the route, level, view and region.

From this directory, export with Python 3.10 or later. Run the tests
with the project's Python environment and Chromium.

```sh
python3 review.py --levels > /tmp/level-200.html
python3 check_levels.py /tmp/level-200.html
```

For the [private desk](../art-previews.md), use a 1440 × 930 cover of
`#south-150-all-roads`, slug `frontier-200` and `--tab south-150-all-roads`
for the ferry reference. The [approved route study](levels.md#two-mainland-routes-and-an-optional-reef)
uses `#wide-180-all` and predates the ferry decision.
Keep the approved overlap study `frontier-levels.1` intact. Reproduce
it from `5c8e5c3` with the same export and open `#wide-10-all`.

## Across the continent

Use [B · Regional loops](journeys.html#b-overview) for travel between
settlements. The owner approved this pattern on 29 December 2026.
Read the [decision and route tests](journeys.md#review-record) before
choosing individual links. The forest density study remains open.

See the [working allocation](journeys.md#world-map-allocation) for all
32 land routes. Edit `wildernessByLink` in [journeys.js](journeys.js)
to update both the private atlas and trip planner. Review changes to
the totals and the corresponding atlas tests together.

### Regional connections

Choose a region on the continent. **Connections** shows playable roads,
ferries and trails together with the proposed wilderness walks. Grey
pins reserve future stops. Select a line for its route diagram or a blue
arrow for the neighbouring region. The cards under the map show the
whole crossing, including unplaced stops that have no assigned side of
the border. **Geographic pins** returns to the painting and local sites.

For example, open `/#world/N07`. The solid road between Veyra and Kite
School is usable today. Both dashed walks between Floating Stones and
Sky Anchor need new grounds. Their grey pins are schematic.

[Regional layouts](region-layouts.json) only place symbols. A dot leaves
a cell empty and `>N07-05` illustrates the syntax for an exit keyed by
its route. Use an exit only for a trip that leaves the region. The
builder reads connections from the trip plans and the game. The atlas
test compares each displayed neighbour with the room exits, treating
each travel room as one connection between its endpoints.

### Review a route

In the private atlas, click a land line or choose **Wilderness plan**.
Open `/#world/wilderness-n02-02` for the fork at Bobbin Bank.
The map shows each stop once. Hover over a pin or focus it with the
keyboard to highlight its neighbours. Dashed pins reserve locations.
On wide screens, use **Expand map** for a larger view. On a phone, the
map runs down the page. The painting shows the surrounding landscape.
The pins show connections and do not give exact distances or directions.
Below the map, read each path from top to bottom. A repeated stop is a junction.
Select a named stop for the location, artwork and current exits. The link
at the top of a hunting ground returns to its route. Solid green lines
connect places in the game. Dashed gold lines propose a connection.
A grey road can still connect the two settlements directly in the game.

[Trail order](trails.json) is a proposal for review. Each row is one
two-way path. The first path connects the route endpoints `A` and `B`.
Each later path starts at a previous stop and can rejoin at another.
Use the atlas ID for an existing place. An uppercase letter and number
reserve a place on that route. Use H for a hunt, D for danger, S for a
hidden place and F for a field boss. Reuse the same ID at a junction.
Replace every reference to a reserved place on that route when naming it.

When editing [the diagram grids](trail-layouts.json), give each unique
stop in the trail plan a column and row starting at zero. Keep junctions
clear of other lines and leave room for labels. The diagram and the
path cards share the same connections and playability checks.

The land plan counts each location once. Barrier islands and Reef
shallows have separate ferry trips. The published review includes Set 8.
A checkout without those ten grounds shows their reserved names until
the corresponding game data is available. The [atlas builder](../../../tools/art/trails.py)
checks the counts, region, branches and existing hunting trails. This
review does not change game exits or commission new scenes.

Pick **Avoid the lifts** and switch networks. **Plan a trip** accepts any
two settlements. Reverse a trip, try **On foot only**, then compare the
[forest crossings](journeys.html#b-trip-09-10). **First chart** shows
settlements and proposed services. **Copy link** preserves the current
network, trip and travel options.

From this directory, export with Python 3.10 or later. Run the independent
check with Chromium in the project environment.

```sh
python3 review.py --journeys > /tmp/continent-journeys.html
python3 check_journeys.py /tmp/continent-journeys.html
```

Reproduce the approved [private review](../art-previews.md)
`continent-journeys.1` from `3c7ed9e` with the export above. Open
`#b-overview`. Keep the earlier `world-journeys` concept review separate.

## Waterfall forest · N08

[Compare three densities](forest.html#b-compare) for the woods around
towns 09 and 10. Start with [ten wild places](forest.html#b). Choose a
pin or code for a concept and **Copy agent brief**. Switch to
[First visit](forest.html#b-first) to see both towns with the forest
undiscovered. **Terrain** hides the markers and boundary. **Continent**
shows the forest in its wider setting.

Read the [shared concept and audio brief](../waterfall-forest/brief.md)
before taking a single place further. All three plans are proposals.
Use the full reference, such as [N08/B/D1](forest.html#b-d1), in feedback.
The same place keeps its ID between plans. The added places are cumulative.
Use the original settlement map for town positions and the region guide
for borders. Preserve both crossings in future density studies.

From this folder, export with Python 3.10 or later. Run the check with the
project's Python environment and Chromium.

```sh
python3 review.py --forest > /tmp/forest-study.html
python3 check_forest.py /tmp/forest-study.html
```

Without a file argument, the check opens the local page. Verify the three
comparison thumbnails, first-visit chart and clipboard on desktop and
phone. For the [private site](../art-previews.md), use a 1440 × 930
capture of `#b` as the cover. Publish under `waterfall-forest-density`
with `--tab b`. Ask about the density separately from individual places.

### Approved crossings

The owner chose [two independent crossings](forest.html#b-fork) on
29 December 2026. B illustrates the choice. The density remains open.
The [shared crossing](forest.html#b-mist) is an earlier alternative.
**Walk back** reverses both walks. Switch layouts to keep the direction.
Read the [route and sound notes](../waterfall-forest/brief.md#two-independent-crossings).
Reproduce the original density study at `1d844a1` and the approved
`waterfall-forest-crossings.1` at `cf66b74` with the export above.
Use `#b-fork` to open the two routes.

## Towns and cities

[Open all 24 sites](town-sites.html#all), [only towns](town-sites.html#towns)
or [only cities](town-sites.html#cities). The owner approved the
[spacing of eight cities and sixteen towns](town-sites.md#review-record)
on 24 December 2026. Individual pins outside Caelbridge remain proposals. Select a
number or crest, then **Zoom to site** to inspect the ground under it.
**Terrain only** hides all markers. **Copy link** shares a view.
**Copy agent brief** prepares one site for a later design session.

Export the page with Python 3.10 or later from this folder. Run the check
with the project's Python environment and Chromium.

```sh
python3 review.py --towns > /tmp/continent-town-sites.html
python3 check_town_sites.py /tmp/continent-town-sites.html
```

The check also runs without an argument on the local page. It checks all
24 points against the region guide, marker spacing, click targets and
brief references. Inspect each site on the painting as well, since the
regional shapes include water. Test the switches, close views and shared
links on desktop and phone. For the [private site](../art-previews.md),
capture the `#all` view at 1440 × 930 as the PNG cover. Publish under
`continent-town-sites` with `--tab all` in the library. Keep the approved
`continent-town-sites.1` in History. Reproduce that review at `894cb1b`.

## Major city sites

Start with the [eight-city layout](city-sites.html#eight) preferred by the
owner on 24 December 2026. Caelbridge is the only approved site. Select
a pin to zoom or copy a brief. From the [ochre canyons](city-sites.html#eight-N06)
compare the three eastern cities. The [four and six city alternatives](city-sites.html#eight-compare)
remain available for comparison. See the [review record](city-sites.md#review-record).

Use **MapleStory & route estimates** to vary the number of land routes
for [24 settlements](city-sites.html#eight-routes). The previous
[18-settlement comparison](city-sites.html#eight-t18-routes) is still
available. Route counts remain estimates. **Copy link**
preserves the layout, both estimates and the camera.

Run these commands from this folder with Python 3.10 or later.

```sh
python3 route_count.py
python3 review.py --cities > /tmp/continent-eight-cities.html
```

Open the export without a fragment and check that eight cities appear.
Verify the pin positions, approved shores, eastern site links, alternative
layouts, scale control and copied briefs. Capture the eight-city view at
1440 × 930 as the PNG cover. Use `continent-city-sites` with `--tab eight`
in the [private library](../art-previews.md). To reproduce the original
comparison, export at commit `3f674dc`. Revision 2 used `2e8c3c0`.
Keep the field guide separate.

## Caelbridge and Glasswater

The owner chose [B, the sheltered inlet](caelbridge-sites.md#review-record),
on 24 December 2026. [Open the inlet](regions.html#inlet) to see Caelbridge
and Glasswater Landing in N02. Select the painting to enlarge the view from
the pier. **Show continent** locates the inlet on the whole map.
**Centre inlet** returns to the two shores. **Copy agent brief** starts
a study of the view home with the approved placement in hand.

The [original comparison](caelbridge-sites.html#compare) preserves three
possible sites for the same pair of shores. Use **Banks** to inspect them
and **Art references** for the established views. Its prompt predates the
decision. Use the field guide for new work.

Export the standalone page from this folder using standard Python 3.

```sh
python3 review.py --sites > /tmp/caelbridge-sites.html
```

The output should match the [reviewed file](caelbridge-sites.md#review-record).
Keep `caelbridge-sites.1` intact on the [private site](../art-previews.md).

## Natural regions

Open the [interactive field guide](regions.html) locally. The owner
approved the [15-region layout](regions.md#review-record) on 24 December
2026. The [brief](regions.md) explains how to start a local design.
Choose a landscape on the painting or in the index. Use **Zoom to region**
for a closer look, **Fit** for the whole map and **Terrain only** to hide
the overlay. **Copy link** shares a region and **Copy agent brief** prepares
a prompt for the next design session. Escape returns from the inlet to
the delta and from a region to the list.

To export a standalone page for the [private site](../art-previews.md),
run this in the current folder using standard Python 3.

```sh
python3 review.py --regions > /tmp/continent-regions.html
```

Open the export at 1440 × 930 with `#inlet` and capture the PNG cover.
Check both shore positions against the placement record, the middle painting,
the phone layout, the region edges and labels, selection from the map and
list, a shared link and the text of a copied brief. Publish the working
reference under `continent-field-guide` with `--tab inlet` in the library.
Keep the approved `continent-regions.1` review and terrain review intact.
To reproduce the original regional review, run the exporter at commit
`dc258d9`.

## Continent scale

Open the [continent drawing](continent.html) or the [original PNG](continent-01.png).
The owner accepted the [scale of terrain study 01](continent.md) on
24 December 2026. Use it as the reference for regional sketches. Keep
new routes, names and additional settlement locations open.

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
