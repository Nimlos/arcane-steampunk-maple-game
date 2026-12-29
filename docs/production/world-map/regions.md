# Natural regions of the new continent

**The owner approved the 15-region layout for planning on 24 December 2026.**
[Open the atlas](regions.html) and select a landscape. Use N01–N15 at
the [accepted continent scale](continent.md). Each can hold many local
areas. The five index headings help find a region. The numbers carry no
travel order, difficulty or place count.

Use the broad shapes as a reference. Exact boundaries, climate, wildlife
and sound details remain suggestions for local studies. A region can
include rivers, cities, wild country and many different ways through it.

## The western gulf

Keep the [barrier islands](regions.html#N01) and the
[reed delta](regions.html#N02) separate. Imagine standing on two shores
within sight of the same high ridge. On the outer shore, a breaker rolls
pebbles back down the beach and the trees bear scars from salt spray.
Inside the gulf, silt settles among roots. You notice the tide turning
because the reeds lean upstream. Later artists, writers and audio designers
can pick out either shore from that difference alone.

The opening expedition occupies [one sheltered inlet](regions.html#inlet)
in N02. Caelbridge climbs the wooded northwest headland. Glasswater Landing
sits across the water on the southeast reed bank. Keep the reed bank wild
and leave the city room uphill. The [placement record](caelbridge-sites.md)
gives the approved reference points and the view back to the city.

## Review record

The owner accepted the level of detail across the continent, including
the split between N01 and N02. The reviewed overview was
`continent-regions.1` (whole map, no tab), exported from `dc258d9`.
The original review and its copied prompt use the earlier proposal wording.
Use this decision for new briefs. The field guide updates the status text
and the handoff while retaining the reviewed drawing and region data.

| Reviewed file | SHA-256 |
| --- | --- |
| Standalone review | `6dd898233d076f7cdf39a68a46350f670c5024347181e187df73bccb34fcc659` |
| Region records and boundaries | `fb24fc7652df0fde71dd9e70be174f28080e24a2c0fda796bf1c930a875bdd63` |

## Read the land in a side view

- **Follow the water.** A stream from the ice basins (N04) drops over
  the waterfall forest (N08) and spreads through the reed delta (N02).
  Try showing the same pale gravel in a fast headwater, a plunge pool
  and a thin stripe among the reeds. Its surroundings tell you how far
  the water has come.
- **Look above and below the same cliff.** Exposed uplands (N07) show
  the shadow of suspended stone on grass. In the lee, the violet foothills
  (N09) show lift at the scale of a single heavy bead crawling up bark.
  The two effects echo the [world's aether](../../art/style-guide.md#the-world-thread).
  Most plants and animals can live ordinary lives.
- **Tell similar shores apart.** In the east, the inland sea (N10)
  leaves lines of shells as the water recedes over months. The ocean
  beyond the fog peninsulas (N11) moves in a different rhythm. Let the
  line of wet lichens show where the fog reaches over a ridge.
- **Show the age of the ground.** Trees give way to ferns and pale crust
  on the basalt shore (N14). Put loose dark sand under a breaking wave
  and a calm nursery of bright fry on the sheltered reef (N15). The
  change in water movement should read even without colour.

For a later test, put two neighbouring **640 × 360** side views beside
each other. Hide the labels. Can an explorer recognise the common landmark,
point out what changed and guess which way the land continues? Try the
return view too. The water and vegetation here suggest visual cues.
Floods and seasons imply no timed events or changes to shared layouts.

## Audio

Use the sound notes in [the region records](regions.js) to make the terrain
recognisable with eyes closed. Let the common source carry across a change
of landscape. For the gulf, pull the distant surf behind the tree line
until the rustle of stems comes forward. Leave space between the close
sounds so the returning listener can pick out a footfall or warning.
Keep music continuous where it serves the same journey. A line on this map
is no reason to restart a cue. No new recordings or scores are commissioned.

## Use a region in a future session

Choose a landscape and use **Copy agent brief**. The prompt includes the
region's identity, adjoining terrain and a question to test. **Copy link**
opens the same record on the same revision. Zoom in and centre a feature
inside the selected landscape to include it in the prompt. The brief
records the centre in original image pixels and a local link, so a future
agent can locate a particular bend or hillside. At Fit the brief describes
the whole region. A small study could start here.

> $creative-director Explore one inlet of N02 where the reeds meet water
> sheltered by N01. Use docs/production/world-map/regions.md and regions.js.
> Compare two ways the shore could reveal the turning tide from the side.

Keep the reference scale. An N02 brief includes the approved shores of the
[Caelbridge and Glasswater expedition](../caelbridge-expedition/README.md).
Select **See Caelbridge & Glasswater** in N02 for a brief about the inlet
itself. Check the [settlement map](town-sites.html#all) before studying
a local site. Preserve the [approved spacing](town-sites.md#review-record)
of eight major cities and sixteen smaller towns. Only Caelbridge has a fixed site.
Leave room for wild areas and inland societies.
Further names, inhabitants, routes, connections, bosses, hunting grounds,
levels and distances remain open.
Touching regions tell us where conditions change. They promise no passage.

Once the owner chooses a playable place, start its own
[shared area brief](../README.md#design-a-new-area) with the parent N code
and the specific corner of the painting. Bring in the Audio Director at
concept stage to plan music, ambience, surfaces and effect triggers together.
Follow the existing studio workflow for review and any subsequent commission.

## Maintaining the overlay

The [data](regions.js) contains the text, label anchors and shared edges.
Coordinates use the original 1536 × 1024 painting, measured from the top left.
Each edge has two region IDs and a list of points. Interior edges carry a
transition note visible from either side. An empty second ID closes the
selection at sea. These outer contours include nearby water around islands.
The atlas draws only interior edges until a region is selected.

A link such as [one corner of the delta](regions.html#N02,4,0.27,0.49)
stores the ID, zoom and fractional centre of the drawing. The larger screen
dimension may reveal more of the surroundings on another device.

Keep endpoints identical at a junction. Trace each common edge once.
Check that each outline closes around its ID and that shared boundaries
line up at high zoom. Preserve IDs when refining the same landscape.
See [export and review](README.md#natural-regions) for the private site.
