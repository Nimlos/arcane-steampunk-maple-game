# Game data

The game embeds the map and tuning files. To test tuning from disk, run
`ARCANE_TUNING=data/tuning.json make game` for Caelbridge or
`ARCANE_TUNING=data/tuning.json make pump` for the pumping station.
If the file is invalid, the game stops with an error that names it.

After you change tuning or the Tiled map, run `go run ./cmd/gamelint` from the repository root. It
checks both files without opening a window and writes every problem it finds, with
where it is and how to fix it, as JSON. See `cmd/gamelint/README.md`.

## Connected world

The normal game adds [world/routes.json](world/routes.json) to the
Caelbridge rooms. Follow the [world guide](../docs/production/world-map/playable.md)
to update links, replace a grey room or try a location directly.
`make caelbridge` keeps the original eight rooms in isolation.

## Caelbridge route

[route.json](routes/caelbridge/route.json) lists the normal starting room
(`start`) and the ordered room IDs (`rooms`). Set each ID once. Keep
`plaza` for defeat recovery and choose a start on land. Practice starts
override the starting room. Room order controls loading only. The
[regional chart](#regional-chart) has its own browse order and home marker.

The eight version 1 room records in [routes/caelbridge](routes/caelbridge/) follow
the [reviewed layout](../docs/production/caelbridge-expedition/layout.md).
Each filename matches its map ID. Coordinates use pixels. Floor and shelf
edges use the 16 px grid. A shelf spans its left edge up to, excluding, its
right edge. Patrols and safe intervals give inclusive centre positions.
Keep the patrol list in marker order. Equal patrol bounds for the same
body size give two creatures the same area.

In the [hunting ground playtests](../docs/production/world-map/hunts-2.md),
optional `banks` raise the solid ground. Each entry gives the left
edge, exclusive right edge and top y in pixels on the same grid as
shelves. Order them left to right without overlap. Keep spawns, exits,
arrivals and floor patrols on the base floor. Update the [route
records](../docs/production/world-map/hunts.json) and scene placements,
then regenerate the [rooms](routes/hunts/) with the [exporter](../tools/art/export_hunts.py).

Connect rooms through their `exits`. Every room must be reachable from
`start`. Give each connection one exit in each direction, including
secret paths. Set `to` to the other room’s ID and `via` to the entrance
label. Keep the whole exit band (`x` ±16 px) on safe ground, clear of
other bands, spawns and recovery. The arrival position (`at`) must be
safe and outside all destination exit bands.

The compass uses the nearest visible exits on either side of the
traveller. Standing at a door gives its Up prompt priority. Local lists
every visible exit from left to right. Uncharted paths use the west or
east half of the room for their labels. When several visible doors share
one half, number them from left to right, counting known doors too.
Hidden doors take no number until discovered. Reordering the records
leaves the labels unchanged.

The cabin alone shares one door between two exits. Each `from` names
one departure shore (`terminal` or `landing`), and `to` names the opposite
shore. Both shores must be stations.

Run `go test ./internal/expedition` after changing route data. It compares
the embedded maps with the layout and checks the compiled terrain, patrols,
entrances and traversal. The game validates the whole graph on the
default launch at Central Station.

## Commission world map

[continent.json](world/continent.json) supplies public geography for the
Caelbridge Map tab. The [loader](../internal/atlas/continent/chart.go)
reads the 15 regions in N01 to N15 order. Each includes the anchor and
landscape from [the field guide](../docs/production/world-map/regions.js).
Use the original 1536 × 1024 coordinates for anchors and points.
Only `labelOffset` uses pixels on the 468 × 268 game sheet. Directional
selection follows these adjusted labels.

The `edges` list follows the field guide’s 1536 × 1024 control points.
Give a coastline one region ID and a shared boundary two. For each
region the ends must join into one closed outline. The World map traces
the selected region, including regions without settlements. Only site
inspection highlights an individual place. These outlines are visual
guidance and grant no travel access.

- Use the [eight-city study](../docs/production/world-map/city-sites.js)
  and [16 towns](../docs/production/world-map/town-sites.js) for spacing.
  Preserve unique site IDs. Apart from Caelbridge, positions, role labels
  and descriptions are working references.
- Keep Caelbridge first in N02 at (396, 470) and the separate landing at
  (411, 485). Only Caelbridge opens the live regional chart.
- The scheduled N14 to N15 ferry links regions. Its dotted line conveys
  no dock location or travel permission. Keep the reef free of settlements.
  Playable exits and personal discoveries stay on the regional chart.

Run `go test ./internal/atlas/... ./internal/menu ./cmd/game` to check the
data, navigation, text fit and [controls](../docs/production/caelbridge-expedition/playtest.md#find-your-way).

## Regional chart

[world/caelbridge.json](world/caelbridge.json) places the Glasswater expedition
in the Reed delta (N02). Give each playable area one stop with the same ID.
The Map tab and Character progress dots follow the order of the stops.
The [atlas loader](../internal/atlas/chart.go) draws connections from the
route exits, so moving a marker or changing the browse order leaves travel intact.

- Set `x` and `y` in 640 × 360 screen pixels. Offset the label vertically
  with `labelDY` and choose a zero-based [glyph](../docs/art/studies/map-01-markers/).
- Set `camera` to the horizontal preview position in world pixels. A
  `ferry` stop uses the passing scenery and colours both crossing segments.
- Use `charted` for locations the Commission shows from the start. In
  `chartedLinks`, list each published pair of stop IDs once. Both ends
  must be charted and connected by a public exit. The other lines appear
  only after a crossing, even if the traveller knows both ends.
- Ordinary exits from visited stops can suggest an unnamed neighbour.
  A tracked contract can name an unvisited destination. Neither reveals
  a route, landscape or description for an uncharted hunting ground.
- Use `detail` for the default description. Optional `guidance` entries
  replace it when the current objective matches one of their `targets`.
  Give directions along an unpublished connection a `via` field with
  the next stop ID. This waits for the traveller to learn the connection.
  Keep ungated text, including quest and dialogue clues, safe to read
  without knowing any secrets.

### Hunting guidance

Give every stop with patrols one entry in `hunts`, keyed by stop ID.
Leave safe stops out. Supply both `min` and `max` as inclusive suggested
hunter levels from 0 to 200. Equal endpoints suggest a single level.
Ranges may overlap. Add one line of `advice` about fighting or crossing
this ground, without naming hidden features or other destinations.

The regional card appears after entry. It names one encounter from the
route’s patrols, preferring the first tough patrol on a mixed ground.
The rank belongs to the monster. The suggested levels describe the
hunter and never affect travel, combat or XP. The expedition still caps
at level 1. Check the text at 640 × 360 with `TestHuntCardFit`.

### Discovery

The playable route records carry discovery flags. Update the matching
[layout](../docs/production/caelbridge-expedition/layout.json) too.

- Set `station` on a station or dock. Entering the area discovers that
  station. Boarding requires only the departure station. The opposite
  shore is discovered when the traveller steps off the ferry.
- Set `secret` on an area to omit it from the chart, progress totals and
  entrance signs until visited. Set `secret` on an exit to hide just that
  entrance until the traveller uses Up there. The return entrance can
  be hidden independently. Its directions stay hidden until used as well.
  The Reedbank vein remains a field discovery outside the regional chart.

Run `go test ./internal/atlas ./cmd/game` after editing the chart.
The regular trip still follows the reviewed path through Reedbank.
[The loop fixture](../internal/expedition/testdata/loop/) replaces two
rooms for [loader and traversal tests](../docs/production/caelbridge-expedition/README.md#loop-traversal-tests).
The game embeds neither replacement.

## Local maps

[Local inspection](../internal/atlas/local.go) uses the selected stop’s
route geometry. Give each landmark a matching entry under `landmarks`
in [caelbridge.json](world/caelbridge.json), keyed by its exact route
name. Supply a short `heading` and a `detail` of up to four lines.
Set `npc` for a person and use `label` to replace an internal name.
For example, the Commission anchor marks the Commission clerk. Scene
extras without route anchors remain in the illustration.

An authored world room can supply `data/world/<id>.notes.json` alongside
its `.room.json`. Include the stop’s `detail` and the same `landmarks`
object described above. See [Keelward](world/city-n03.notes.json). The
regional preview centres on the room’s spawn. While the notes file is
absent, the map uses location and landmark names from the layout.
Set `panorama` on a landmark to show the full camera when the close-up
would miss the subject, such as a ship hanging above the street.

Keep these notes safe to read before discovering neighbouring areas.
Local shows a visited room’s visible exits and uses the regional chart’s
known links to decide which destinations to preview. The boarding gate
determines which shore the cabin door previews. While aboard, the live
journey takes precedence. The room illustration follows the paused scene
and the sluice state. Only the traveller who found the vein sees its
local marker and glow.

Run `go test ./internal/atlas ./internal/menu ./cmd/game` to verify the
notes, marker spacing, discovery rules and controller navigation.

## tuning.json

Both routes share this tuning. Every value is a whole number above zero, and an
unknown or missing key is an error. Speeds are in sub-pixels per tick: a pixel is
256 sub-pixels, and the game runs 60 ticks a second. Times are in ticks, and
health and damage in hit points (HP), and experience in experience points (XP).

| Key | Meaning |
|---|---|
| `player.width_px`, `player.height_px` | The player's body, in pixels. |
| `player.walk_speed` | How far the player walks in one tick. |
| `player.jump_speed` | The player's upward speed when a jump starts. Keep it a multiple of `gravity` so a jump lands on the tick it reaches the ground. |
| `player.gravity` | The downward speed an airborne player gains each tick. |
| `player.max_hp` | The player's full health, in HP. The player starts with it. |
| `player.max_mp` | The player's full mana (MP). Each playable room starts and restarts with it. |
| `player.mp_recovery_ticks` | How many ticks of active play recover 1 MP, up to `max_mp`. Partial ticks survive a respawn; menus, the skill choice and rooms out of view don't count. |
| `player.protection_ticks` | How many ticks a contact hit protects the player from every monster's touch. A hit on tick T protects until tick T + this; a monster still touching then hits again. |
| `player.knockback_speed` | How far a contact hit shoves the player sideways, away from the monster's center, on each tick of the shove, in sub-pixels. The shove adds to the player's walk, keeps their vertical speed, and stops at walls and the map's sides. |
| `player.knockback_ticks` | How many ticks the shove lasts. The shove's length is `knockback_speed` times this. |
| `attack.reach_px` | How far the melee attack's box reaches past the front of the player's body, in pixels. The box starts at the player's center and is as tall as their body. |
| `attack.impact_ticks` | The first tick that can connect, counting the start as tick zero. |
| `attack.hit_recovery_ticks` | The tick of a swing that hit, counted the same way, on which the next swing can start. More than `impact_ticks`. |
| `attack.miss_recovery_ticks` | The same for a swing that missed. More than `impact_ticks`. |
| `attack.damage` | How many HP a hit takes from the monster. |
| `monsters.<kind>.width_px`, `monsters.<kind>.height_px` | A monster kind's box, in pixels. The kinds are `ordinary` and `tough`. |
| `monsters.<kind>.walk_speed` | How far a monster of the kind walks in one tick. |
| `monsters.<kind>.turn_pause_ticks` | How many ticks it stands at each end of its patrol before it walks back. |
| `monsters.<kind>.respawn_ticks` | How many ticks a removed monster stays away before it comes back at its marker. |
| `monsters.<kind>.contact_damage` | How many HP its touch costs the player. |
| `monsters.<kind>.hp` | A monster's full health, in HP. With `attack.damage`, it sets how many hits defeat the kind. |
| `monsters.<kind>.chase_speed` | How far a monster of the kind walks in one tick while it chases the player who hit it. |
| `monsters.<kind>.xp` | How many experience points (XP) the player earns for defeating a monster of the kind with an attack. |
| `progression.level_1_xp` | How many XP a level-0 player needs to reach level 1. |
| `skills.<skill>.reach_px`, `impact_ticks`, `hit_recovery_ticks`, `miss_recovery_ticks`, `damage` | A job skill's swing, as the `attack` keys tune the basic attack's. `<skill>` is `heavy_strike` or `sweep`. `heavy_strike.damage` is more than `attack.damage`. |
| `skills.<skill>.mp_cost` | How much MP a use of the skill costs, at most `player.max_mp`. A swing spends it once when it starts, hit or miss. |

A monster patrols the ground under its marker. It turns at walls, ledges,
area edges and approaching patrols. Neighbors on the same stretch of ground
try to leave 4 pixels between their bodies, adjusting by at most 1.5 pixels
per monster per tick. Staggered monsters only move from knockback. Wounded
monsters whose bars would overlap show their bars on separate rows.

The player walks at 150 pixels per second. Terrain collision uses the full
24 × 48 pixel body. Contact damage uses a box inset by 2 pixels on every
side. An unstaggered monster must overlap this smaller box to deal damage.
Only the first eligible monster in map order hits. The hit costs
`contact_damage`, shoves for `knockback_ticks`, and protects against all
monsters for `protection_ticks`. A lethal hit returns the player to the spawn
at full health with no shove. Contact alone never starts pursuit.

J or the left face button swings toward the last horizontal input. Hold to
repeat as soon as recovery ends. The dark visor follows the player's current
facing. Turning mid-swing leaves that swing's direction locked. Walking,
jumping and steering remain available.

The basic attack checks for a hit on ticks 8 through 11, stopping at the first
connection. Custom recovery settings can shorten that window. The box reaches
32 pixels beyond the player's front edge. Targets must overlap it beyond a
shared edge, with no solid terrain in between. Prefer centers in front, then
the shortest horizontal distance between centers. Ties favor the monster hit
least recently, then the lowest marker ID. A basic swing damages one target once.

A survivor flashes and cannot move under its own power or deal contact damage
for 12 ticks (ordinary) or 8 ticks (tough), including the impact tick. Over the
next four ticks the hit pushes it along the swing direction by up to 8 or 4
pixels respectively, stopping at patrol bounds. It then finishes the stagger
and pursues at `chase_speed` until the player leaves its area or respawns.
It keeps its remaining health. A defeated monster disappears immediately and
returns at its marker after `respawn_ticks` at full health. Respawning the
player cancels any current swing.

The balance is provisional: three hits defeat an ordinary monster and eight a
tough one.

A fresh expedition starts the player at level 0 with no XP and no points. Each
monster the player's attack defeats pays its kind's `xp` once, on the tick of
the defeat, before the touch of any monster that survives. A debug removal,
a monster's touch, a hit that leaves it health, and its respawn pay nothing; a
respawned monster pays again when it is defeated again. On the tick the XP
reaches `progression.level_1_xp` the player reaches level 1 and gets 1
unspent skill point and 5 unspent attribute points, once. Level 1 is the box
playtest's last level: the XP stops at the threshold, so an overshooting
defeat and every defeat after level 1 add nothing more. Falls and lethal hits
send the player back to the spawn with their XP, level, and points.

The balance is provisional: 10 XP an ordinary monster, 25 a tough one, and 30
for level 1, so the yard's three ordinary monsters are enough.

At level 1, Enter or Start opens the skill choice while the player has a skill
point and has learned no skill on this expedition. The world stops while it is
open. Left and right select Heavy Strike or the sweep, Enter or A spends the
point and learns the selected skill together, and Escape or B closes the choice
and keeps the point. Every action needs a fresh press, so a button held through
the choice neither swings nor jumps until it is pressed again. A respawn keeps
the learned skill; a fresh expedition starts without one.

L, or the top face button on a gamepad, uses the learned skill once per press,
when no swing is under way and the player has at least the skill's `mp_cost`
in MP; a press that comes too early or too poor does nothing and spends no MP.
A started swing spends the cost once, whether it hits, misses or is interrupted. When the skill and the basic attack start on the same tick,
the skill wins. The basic attack stays available. Heavy Strike hits the closest
monster in its box, as a basic swing does, for its higher damage. The sweep
hits every monster in its wider box once. Both skills resolve on a single
impact tick and apply the same stagger and push as a basic attack.

The balance is provisional: Heavy Strike does double the basic damage at the
basic reach, and the sweep does the basic damage to each target at double the
reach. Both cool down for 120 ticks.

Holding R, or Start on a gamepad, for 60 ticks in a row restarts the
expedition: on the 60th tick the world becomes the one the game launched, with
the same map and tuning, and nothing else happens on that tick. Letting go
earlier cancels the hold, and the button must go up before it counts again. The
first time on a run that the player stands in the spring, a banner shows for
120 ticks; neither is tuned in `tuning.json`. See `docs/box-playtest.md` for
the routes.

## maps/box-expedition.tmj

The box expedition, authored in [Tiled](https://www.mapeditor.org/) and loaded as
Tiled JSON. Open it in Tiled, edit, and save; `ARCANE_MAP=data/maps/box-expedition.tmj
go run ./cmd/game` reads it from disk instead of the built-in copy. Keep the map
orthogonal and finite, with square tiles, and save tile layers as CSV.

`box-tiles.png` is a placeholder tileset so Tiled can show the terrain. The game
ignores the tileset: any tile on the terrain layer is solid.

| Layer | Kind | Meaning |
|---|---|---|
| `terrain` | Tile layer | Any tile is solid ground. Empty cells are air. The player falls off the bottom of the map and starts again at the spawn. |
| `placements` | Object layer | The objects below, told apart by their Class. |

| Class | Shape | Meaning |
|---|---|---|
| `spawn` | Point | Where the player's feet start. Exactly one. |
| `area` | Rectangle | A named part of the expedition. The map needs `yard`, `pipe`, and `spring`. |
| `monster` | Point | Where a monster's feet start. Its string property `area` names the area it belongs to, and the point lies inside that area. Its string property `kind` is `ordinary` or `tough`. |

A walking player must cross the map both ways: from the spawn in the yard, over
the pipe, to the ground in the spring, and back, jumping only where terrain stops
them, never falling off the map, and never losing all their health to the
monsters they walk into. `gamelint`'s `map.reach-001` checks it.

Placements sit on whole pixels and never inside solid terrain. An unknown class is
an error, and the game stops with an error that names the file.
