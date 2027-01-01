# Hunting grounds · Set 1

**31 December 2026 · Ten approved Walk 01 assemblies in the game**

On the [private desk](../art-previews.md#browse-world-art) open
**Hunt concepts** at `/#world/hunts-1`. Each card pairs
the approved painting with its featured pixel view. Try **Walk the route**
to climb the platforms, **Guided walk** to visit both ends, and **Ledges**
to compare the visible tops and collision. **Replay motion** returns to the
featured view. The [inventory](../../art/plans/set-1.md) gives source counts,
camera choices and route checks. See [Set 2](hunts-2.md) for the other
mainland regions.

Start with **A sheltered clearing**. The spray stops at the root and a
low perch overlooks the hunt. Compare it with the open chase in
**Grass above the spray**. For a first visit to the delta, compare
**Kite Weir** with **Lantern Fen**. One gives a solo player a lookout.
The other gives two friends a pool each.

## What connects

- Keep [both forest crossings](../waterfall-forest/brief.md#two-independent-crossings).
  Water clocks leads to H1, the mist crossing and H2 on one side,
  H4, the exposed ledge and [H3](../fern-pools/brief.md) on the other.
  Both reach Moss nurseries. H5 leads away from the nursery towards the
  optional recess. H3 already has its own study and development playtest.
- Try the four overlapping [Reed delta bands](../reed-delta/README.md#grounds-in-design).
  Keep Glasswater Landing safe. R1 forks to R2 and R3. They rejoin at
  R4 on the way to Reed weaving.
- The [regional hunting study](levels.md) suggests Kelp beds near
  Kelp gardens and The violet grove near Moth watching. Try each from
  its nearby town. Leave the far crossing open.

## Play in the game

Use `make world START=bobbin-bank` to take either branch of the fork on
screen four. They meet on the first screen of Loom Reach. Cross the six
screens to reach Reed Weaving. At Alder Bank look for the hidden hollow
under the ridge on screen three. Tap Up on the ground to travel.

For an isolated practice session use `make hunt HUNT=alder-bank`.
The left plate leads to Glasswater Landing and the middle plate on the
pier brings you back. In the browser, choose **Game playtest**, download
the HTML file, open it locally and press **H**. Picking a ground starts a
new run with all its [world connections](playable.md).

| Game label | Connected `START` | Practice `HUNT` |
| --- | --- | --- |
| Alder Bank | `n08-h1` | `alder-bank` |
| Dry Clearing | `n08-h2` | `root-clearing` |
| Braided Stream | `n08-h4` | `braided-stream` |
| Spray Meadow | `n08-h5` | `silver-grass` |
| Bobbin Bank | `bobbin-bank` | `bobbin-bank` |
| Kite Weir | `kite-weir` | `kite-weir` |
| Lantern Fen | `lantern-fen` | `lantern-fen` |
| Loom Reach | `loom-reach` | `loom-reach` |
| Kelp beds | `kelp-beds` | `kelp-beds` |
| Violet Grove | `violet-grove` | `violet-grove` |

## Art estimates

These are first estimates for the illustrated view and named approach
pieces in each brief. Counts include the same reused source again if
another ground needs it. Animation frames and repeated placements count
once within a study. Complete routes will need further pieces. Reconcile
the inventory against approved references before commissioning assets.

| Study and brief | Hunter levels | Screens | Reuse | Adapt | New | Total |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| [H1 · An easy riverbank](../alder-bank/brief.md) | 8–12 | 4 | 15 | 2 | 16 | 33 |
| [H2 · A sheltered clearing](../root-clearing/brief.md) | 6–12 | 3 | 10 | 6 | 12 | 28 |
| [H4 · A braided stream](../braided-stream/brief.md) | 12–17 | 5 | 12 | 4 | 7 | 23 |
| [H5 · Grass above the spray](../silver-grass/brief.md) | 17–24 | 6 | 4 | 4 | 10 | 18 |
| [R1 · Bobbin Bank](../bobbin-bank/brief.md) | 1–3 | 4 | 4 | 5 | 15 | 24 |
| [R2 · Kite Weir](../kite-weir/brief.md) | 3–6 | 5 | 6 | 5 | 17 | 28 |
| [R3 · Lantern Fen](../lantern-fen/brief.md) | 5–9 | 4 | 2 | 6 | 17 | 25 |
| [R4 · Loom Reach](../loom-reach/brief.md) | 8–12 | 6 | 1 | 4 | 21 | 26 |
| [K1 · Kelp beds](../kelp-beds/brief.md) | 5–9 | 5 | 0 | 4 | 19 | 23 |
| [V1 · The violet grove](../violet-grove/brief.md) | 10–16 | 5 | 3 | 5 | 17 | 25 |
| **Across studies** | | **47** | **57** | **45** | **151** | **253** |

## Approved environment pass

The ten environments cover 47 screens and 99 optional platforms. The
continuous lower path remains accessible without jumping. Look for an
interesting change on the return trip, such as a different landing or a
shortcut under the timber. Check the 48 px Traveller against the quietest
and busiest poses. Review each ground independently.

The ten approved scenes replace their grey rooms in the [game](playable.md).
They keep the existing location IDs and connections. Population and sound
have separate passes.

## Earlier route sketches · 31 December 2026

These results describe the earlier movement sketches before walk 01. The original paintings and their figure positions stay as drawn. Use the floor and ledge coordinates in the [route records](hunts.json) for the current walk. The earlier dimensions in the individual concept briefs describe the initial proposals.

All ten routes now fit the 16 px collision grid. A scripted climb in the browser visited all **48 landing surfaces in each direction** with room for the full 24 px body. Walking off each of the 96 ends with direction held eventually returned the Traveller to the bank. A lower shelf can catch the player first. Each route also has a continuous floor with no mandatory jumps.

For the climb, start at x80 or 80 px from the far boundary. Hold direction and press jump when grounded 48 to under 50.5 px before the near edge of a level or higher surface. Count full support only when the centre is at least 12 px inside both edges. For recovery, start 12 px inside each lip and walk out without jumping. The guided preview climbs east and takes the easier way home. These checks used the actual sketch simulation. Combat spacing and human timing remain open.

| Ground | What to try | Measured result |
| --- | --- | --- |
| An easy riverbank | Coming home from the mist, use the new root at x864–976 to climb to the alder. Walk underneath to skip the climb. | The westward pass reached all four tops in three jumps. The earlier westward pass missed the alder. |
| A sheltered clearing | Jump right from x544 to the dry perch and walk off the end. Stop before the leaves. | The perch now ends at x720. Landing on the bank moved from x838.5 to x776.5, 83.5 px before the proposed near patrol limit at x860. Even after 18 more walking ticks, 38.5 px remain. Verify the eventual body and pursuit range separately. |
| A braided stream | Follow the gravel across the shallow bed or miss a bar and keep walking. Regain the higher path by jumping onto a later bar. | Short outer lips now end the crossing at x576 and x1968. Both approaches meet the exposed floor at y272. The bars rise 16 px and the root rises 48 px. The lower route stays open under the bars. |
| Grass above the spray | Chase along the turf, then return on the fallen log. | Both ends rise 32 px to a stump and another 48 px to the 384 px log. Two jumps reached the log from either side. |
| Bobbin Bank | Practise on the three frames, then find the kite tails or lamps. | The two-jump climb ends by x1840. The whole last view remains clear for the fork. |
| Kite Weir | Scout the far end of the upper deck before choosing where to descend. | The existing 608 px centre span stays intact. Only the first 320 px of it fit ahead at x1296. |
| Lantern Fen | Swap pools under the tunnel or cross the two woven racks. | Both original 144 px racks and their 32 px gap remain. Two jumps visited both tops in either direction. |
| Loom Reach | Drop beneath the diamond cloth and decide which rack to climb back onto. | Two 112 px recovery steps leave 160 px clear between them. The steps rise 64 px above the floor, then the original high racks are another 48 px up. Nine jumps reached all 14 tops each way. Previously the same approach visited 10 of 12. |
| Kelp beds | Try the short return between the three fronds and the basalt bench. Leave the long approach open. | The 224 px bench at x2160 is now 48 px above the bank. From x80, reaching its near edge takes about 13.9 seconds on foot. |
| The violet grove | Meet between the two arrival branches. Use the grass to cross from one to the other. | The two 112 px perches retain the 144 px break. A level jump only travels 102.5 px. Both perches are reachable from the floor. |


## Refresh a study

Use the main checkout’s environment from the worktree root. The first
command produces offline HTML for the gallery. The second runs the
native room, animation and movement checks outside the checkout.
Substitute any Set 1 slug to check one assembly.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
out="$(mktemp -d)"
"$main/.venv/bin/python" tools/art/hunts.py --walk "$out" root-clearing
"$main/.venv/bin/python" tools/art/export_hunts.py --out "$out/native" root-clearing
```

Open `root-clearing-walk.html` in a browser. Use the review question
from the [walk settings](../root-clearing/walk.json). The studio workflow
uses the walkthrough slug from [hunts.json](hunts.json) and refreshes the
private world index after the walks are available. Keep each decision
attached to the reviewed revision.

For an approved scene, check the atlas ID, label and point before removing
`previewOnly`. Forest locations use their Plan B IDs and points, which differ
from the names of the art folders. Regenerate the [route graph](playable.md#replace-a-placeholder) first.
Run the exporter above with `--install` in place of the slug to update all
approved rooms and layers. Test travel from each neighbour.
