# Walk the connected world

Run `make game` from the repository root. Start in Central Station and head
right through the sunlit arch into Founders’ Plaza. **Tap Up at the fountain**
to enter the city gates. The right arch still goes to the koi ferry. At
Glasswater Landing the middle exit leads to Bobbin Bank and the right
exit leads to Reedbank.

Walk with Left and Right, jump with Space and tap Up at a plate to
travel. A held key does not take a second exit. Roads show the town at
the far end. Hunting trails start with directional labels and acquire
names after you cross. The two hidden forest spurs stay off the map
until found. The Map tab shows the current connections and local exits.
Back out to the continent to see the regional loops and your current
region. Hold R to start over with fresh discoveries.

## Try a shorter walk

`make world` starts at the city gates. Give it a location ID to begin a
fresh connected run elsewhere. For example, `make world START=town-05`
starts in Thaw Pastures. Take the rightmost exit to [Ember Fold](hunts-7.md#play-in-the-game).
Return and take the next exit to the left for Snow Line.

| Start ID | Trip to try |
| --- | --- |
| `town-09` | Choose the mist or cliff from Water Clocks. Both reach Moss Nurseries. The cliff crosses Fern Pools. |
| `town-10` | Return via the other forest trail or take the road up to Veyra. |
| `town-02` | Walk back from Loom Reach via either Kite Weir or Lantern Fen to Bobbin Bank and Glasswater Landing. |
| `city-n03` | Start beneath [Keelward's suspended ship](../keelward/brief.md#first-playable-street). Walk right to Captain Iven and press J to talk. Continue east through Shipyard Shelves to [The Last Keel](hunts-6.md#play-in-the-game). |
| `city-n07` | Start at [Veyra’s lift market](../veyra/brief.md#first-playable-street). Walk left to help Edda or ride the tea lift. The two outer arches lead to Floating Stones and Behind Falls. |
| `town-12` | Take the lake ferry to Lake Exchange and come back overland via Floating Orchards. |
| `sluice` | Jump past the ram in Hollow Sluice. Use the plate before the wheel for Quiet Sluice. |
| `storm-crowns` | Climb through Gale Ridge and Gust Gates to Storm Wall. |
| `drying-canopy` | Cross Fog Teeth and Mirror Flight to reach Harbour Halo. |
| `blue-nave` | Take the far right exit to [Night Skate](hunts-8.md#play-in-the-game). The left exit leads back to town. |
| `violet-grove` | Take the middle gate to [Uphill Rain](hunts-6.md#play-in-the-game) or continue to the far right for Pollen Hollow. |
| `basalt-dock` | Board the ferry to Outer Reef. Wait for the countdown, cross to the other door and tap Up to disembark. |
| `outer-reef` | The middle plate leads to Lagoon Eye. The far right leads to Split Lagoon and on to Far Breaker. Take the left ferry back to Basalt Dock. |

In a browser, build a local playtest with
`python3 tools/play/orchard.py /tmp/world.html --start world`. Open the
file locally. Press **H** and choose **Keelward** to begin under the
ship or **Veyra** to begin at the market. All 80 hunt shortcuts and
Fern Pools also start fresh connected runs in this build. The contract and combat practice
shortcuts still open their individual exercises. The existing `make hunt`,
`make ferns` and `make caelbridge` starts retain their isolated routes.

## What the grey rooms represent

The [regional loops](journeys.md) plan supplies 24 settlements, 32 land
links and two settlement ferries. The first 31 ordinary road rooms each
stand for one stretch of country. The remaining land link between towns
09 and 10 uses the two separate [forest chains](forest.js). The
[Reef ferry](levels.md#reef-ferry) is a third service in addition to those
two settlement ferries. The local koi ferry remains part of Caelbridge.

The game currently has 153 rooms. Eight belong to the original expedition.
The other 145 comprise 24 settlements, 31 roads, three ferries, a dock,
81 hunting grounds, two danger areas, two hidden places and one field
boss location. All 81 hunting grounds, Keelward and Veyra have scenery.
The other 62 rooms have a flat grey floor. Keelward keeps its three
roads and hunting trail. Veyra keeps its six roads and two trails.

The full atlas lists **84 hunting grounds**. The 81 above include Fern
Pools and the eight sets of ten. Reedbank Trail, Bellfruit Orchard and
Hollow Sluice belong to the eight original rooms.

The world plan fixes the pattern of connections. Individual endpoints,
lengths and the sites of the two reef stops are provisional. Basalt Dock
uses its regional anchor. Outer Reef uses the hunting ground pin.
Road pins use the midpoint between towns. Junctions grow
to fit their signs. The three new ferries use a ten-second departure
interval and a three-second crossing for this playtest. Discover a
departure station by entering its room. Board there to wait for the next
sailing. No fare, quest or previous visit to the far shore is required.

## Replace a placeholder

The [exporter](../../../tools/art/export_world.py) uses the same
`world.study_network` and `world.connect` functions as the studio map.
The game embeds [the generated routes](../../../data/world/routes.json).
Edit the source studies to change the plan. Keep the existing location ID
when replacing a room, even if its art folder uses another name.

- **Hunting grounds.** Regenerate the world routes first. Then install the
  [native scene and geometry](hunts-2.md#reproduce-the-review) so practice
  starts use the same labels and map pins. The atlas assigns the doors.
  At a junction, set `gates` in [the study](hunts.json) to a map of each
  neighbour's location ID to the plate's centre in pixels. The two
  return trails at Loom Reach share the first screen. The standalone
  practice passage stays out of the connected world.
- **Towns, roads and other destinations.** Supply
  `data/world/<id>.room.json` in the [room format](../../../data/README.md#caelbridge-route)
  with an empty `exits` list, and embed `scenes/<id>/scene.json` and its
  layers in [the art filesystem](../../art/embed.go). The game can share
  [Keelward's layout](../../art/scenes/city-n03/scene.json) with the
  [studio atlas](../../art/scenes/README.md). Embed a separate
  `scenes/<id>/game.json` only when overrides are needed. It takes
  precedence over the studio layout. The loader uses the original neighbouring
  rooms. For a single gate reserve x96. By default, multiple gates run
  from x96 to width minus 96 in connection order. For a street with its
  own spacing, set `gates` in [the art registry](art.json) as in Veyra.
  Include the centre x of every arch keyed by the adjacent room ID.
  A road gets its own ID between settlements. Keep the floor clear at the
  gate and the arrival point 48 px towards the centre. Check both directions.
- **Longer routes.** Insert intermediate locations in the source plan and
  regenerate. Do not copy a second list of connections into a scene.

From a worktree, refresh the data and run the checks with the main
checkout's Python environment.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
"$main/.venv/bin/python" tools/art/export_world.py
"$main/.venv/bin/python" tools/art/export_world.py --check
go test ./internal/expedition ./internal/atlas ./cmd/game
```

`TestWalkWorld` walks from the station to all 145 additions and back
using movement, jumps and Up. `TestWorldTownReplacement` substitutes a
different town layout and checks both the Snow Line and Ember Fold exits. The browser
atlas test compares the embedded route file with the source studies.
