# Game data

The game builds these files into its binary. Change one, then run the game
again; `ARCANE_TUNING=data/tuning.json go run ./cmd/game` reads it from disk
instead, and stops with an error that names the file when the file is invalid.

After you change a file, run `go run ./cmd/gamelint` from the repository root. It
checks both files without opening a window and writes every problem it finds, with
where it is and how to fix it, as JSON. See `cmd/gamelint/README.md`.

## tuning.json

The box playtest's tuning. Every value is a whole number above zero, and an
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
| `player.protection_ticks` | How many ticks a contact hit protects the player from every monster's touch. A hit on tick T protects until tick T + this; a monster still touching then hits again. |
| `player.knockback_speed` | How far a contact hit shoves the player sideways, away from the monster's center, on each tick of the shove, in sub-pixels. The shove adds to the player's walk, keeps their vertical speed, and stops at walls and the map's sides. |
| `player.knockback_ticks` | How many ticks the shove lasts. The shove's length is `knockback_speed` times this. |
| `attack.reach_px` | How far the melee attack's box reaches past the front of the player's body, in pixels. The box starts at the player's center and is as tall as their body. |
| `attack.impact_ticks` | The tick of a swing, counted from the tick it starts, on which it hits or misses. |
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
| `skills.<skill>.cooldown_ticks` | How many ticks after a use, hit or miss, the skill can be used again. A use on tick T allows the next from tick T + this. |

A monster roams back and forth along the ground under its marker. It turns at
a wall, at a ledge, and at its area's edge, so it never falls or leaves its area.

A monster whose box overlaps the player's, by more than a shared edge, hits an
unprotected player: it costs its kind's `contact_damage`, shoves the player for
`knockback_ticks`, and protects them for `protection_ticks`. When several overlap
at once, only the first in the map's order hits. A hit that takes the last of the
player's health sends them back to the spawn with full health and no shove. The
touch never changes the monster's patrol.

J on the keyboard, or the left face button on a gamepad, swings the player's
melee attack toward the way of their last horizontal input. A tap swings once,
and a held button swings again on the first tick the next swing can start. The
player keeps walking, jumping, and steering through a swing. On its impact tick
the swing hits the closest monster whose box overlaps the attack box by more
than a shared edge, with no solid terrain between them; the lower marker ID
breaks a tie. A swing hits one monster at most, once.

A monster that survives a hit chases the player from the next tick, at its
kind's `chase_speed`, without leaving its patrol. It roams again, keeping its
health, when the player's feet leave its area or the player goes back to the
spawn. A hit that takes the last of its health defeats it: it is gone, and
touches no one, until its kind's `respawn_ticks` are up, then comes back at its
marker with full health and roams. A defeat on the swing's impact tick comes
before the monster's touch on that tick. Going back to the spawn cancels a
swing under way.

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
when no swing is under way and its cooldown is over; a press that comes too
early does nothing. When the skill and the basic attack start on the same tick,
the skill wins. The basic attack stays available. Heavy Strike hits the closest
monster in its box, as a basic swing does, for its higher damage. The sweep
hits every monster in its wider box, once each, on its impact tick; every hit
lands, and every defeat pays its XP, before any survivor's touch.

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
