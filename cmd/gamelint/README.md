# gamelint

`gamelint` checks the game's data files and writes one JSON report to stdout. It
opens no window and needs no display or GPU, so agents and CI can run it anywhere Go
runs. It reads the files with the game's own loaders, `internal/tuning` and
`internal/level`, so it accepts exactly what the game accepts.

## Run it

From the repository root:

```sh
go run ./cmd/gamelint
```

Or with make, from the repository root:

| Command | What it runs |
|---|---|
| `make gamelint` | The focused check: gamelint alone, on the repository's data. |
| `make gamelint GAMELINT_ROOT=<dir>` | Gamelint on another copy of the data, such as a temporary broken one. |
| `make check` | The full check: `go test ./...`, then gamelint. |

`make gamelint` prints the JSON report alone to stdout, and the command it runs to
stderr. When a check fails it exits non-zero and adds a `gamelint: failed` line to
stderr, so use it to see the report for broken data. `make check` stops at the first
failing step: when a Go test fails it exits non-zero in `go test`, with no report
and no `gamelint: failed` line. The report and that line appear only once the Go
tests pass.

| Flag | Default | Meaning |
|---|---|---|
| `-root` | `.` | The repository root. The file flags are relative to it. |
| `-tuning` | `data/tuning.json` | The tuning file. |
| `-map` | `data/maps/box-expedition.tmj` | The expedition's Tiled map. |

The file flags take slash-separated paths inside `-root`, such as
`-map maps/draft.tmj`; an absolute path or one with `..` is a usage error.

| Exit status | Meaning |
|---|---|
| 0 | Every check passed. |
| 1 | A check failed or was skipped. The report says which, and why. |
| 2 | A flag or argument is wrong. A message goes to stderr, and stdout stays empty. |

`go run` prints its own `exit status 1` line to stderr when gamelint exits 1. The
report is only ever on stdout, so read stdout alone, for example with
`go run ./cmd/gamelint > "$TMPDIR/lint.json"`.

## The checks

The checks run in this order. A check that needs another is skipped when that one
failed or was skipped, and the report lists the needed checks under
`skipped_because`. Every other check still runs, so one run reports every
independent problem: a broken tuning file and a broken map give two diagnostics.

| Rule | Needs | What it checks |
|---|---|---|
| `tuning.load` | | The tuning file loads: valid JSON, no unknown or missing key, every value a whole number above 0. |
| `map.load` | | The map loads: the rules in `data/README.md`, such as one spawn and the three areas. |
| `tuning.jump-lands` | `tuning.load` | `player.jump_speed` is a multiple of `player.gravity`, so a jump lands on the tick it reaches the ground (see `data/README.md`). The diagnostic's location names both fields, `player.jump_speed, player.gravity`; its reason gives both values and the remainder; and its fix offers the nearest multiples of gravity for the jump speed and the nearest divisors of the jump speed for gravity. The fixtures in `testdata/` show a consistent and an inconsistent tuning. |
| `map.spawn-room` | `tuning.load`, `map.load` | The map is at most 8388607 pixels a side, the most the simulation can measure; the body is no larger than the map; and the body, standing at the spawn, overlaps no solid tile and neither side wall. It builds the player in the simulation, so it uses the body's real bounds from the tuning and the same tiles and side walls as the game's collisions. The diagnostic's location names the spawn and the first tile in the way, from the top and the left, such as `spawn at (136, 288), tile (9, 15)`; a side wall is the column just outside the map, `-1` or the map's width. Its reason gives the pixels the body and that tile cover. The fixture `testdata/spawn-obstructed.tmj` is the shipped map with one tile beside the player's head. |
| `map.reach-001` | `tuning.load`, `map.load`, `map.spawn-room` | REACH-001: the expedition can be crossed both ways. In one simulated world, the level-0 player walks from the spawn in the yard across the pipe to the spring, then back to the yard. Each leg holds the direction of its goal and taps jump whenever terrain stops the player, for at most 1200 ticks (20 seconds). A leg passes when the player has stood on the ground inside the pipe area and then stands on the ground with their whole body inside the goal area. The monsters roam, and their touches hit and shove the player on the way. It fails on a fall off the map, on losing all health to the monsters, on a move larger than a walk, a contact hit's shove while one is going, and falling allow, or on running out of ticks. A defeat's fix points at the monsters' damage and the player's health in the tuning file. The diagnostic's location names the failed leg, its tick, and the player's last position, such as `leg spring to yard, tick 1200, feet at (908, 276)`. |
| `combat.combat-001` | `tuning.load`, `map.load`, `map.spawn-room` | COMBAT-001: the player and both monster kinds can deal damage, with the game's own combat code. For each kind, `ordinary` then `tough`, it runs two duels in a fresh simulated world: the level-0 player's basic attack must hit a monster of the kind on its impact tick and take health from it (`player to monster`), and the player, walking into a monster of the kind, must lose health or be defeated by its touch (`monster to player`). In a duel the player stands on the monster's ground beside it, facing it, half the attack's reach from its body, with no terrain in between; the monster stands still as at a turn of its patrol, and every other monster is off the map. Each duel tries the map's monsters of the kind in order, and the player on the left then the right of each, and passes as soon as one does; it runs for at most 120 ticks (2 seconds). One diagnostic reports each kind and direction that failed. Its location names the monster's kind, its marker ID and position, and the direction of the damage, such as `tough monster 8 at (720, 256), player to monster`, or `tough monster, monster to player` when the map has none of the kind; a duel that ran adds its tick. Its reason says what failed, such as no place for the player to stand beside the monster. The fixtures `testdata/combat-pass.tmj`, the shipped map with the tough monster moved to (800, 256), and `testdata/combat-fail.tmj`, the shipped map with a two-tile wall on each side of the tough monster, show a pass and a fail. |
| `progress.prog-001` | `tuning.load`, `map.load`, `map.spawn-room` | PROG-001: training unlocks the first skill choice, with the game's own XP and skill-choice code. A fresh expedition must start at level 0. The player then defeats the ordinary monsters of the yard, where the expedition starts, with the basic attack until level 1: each defeat runs as a COMBAT-001 duel, in a fresh simulated world with the player's XP and points carried over, as a respawn keeps them, trying the yard's ordinary monsters in order and the player on the left then the right of each, for at most 1800 ticks (30 seconds) a defeat. Training stops after 100 defeats, a safety bound and not a tuning target. From copies of the level-1 state on the tick the player reached it, it exercises each starting skill, Heavy Strike then the sweep: a menu press must open the choice, a move toward the skill's side must select it, a confirm must spend one skill point on it and close the choice, and a press of the skill button once it is ready must swing it. A training failure gives one diagnostic: `yard, ordinary monsters` when the yard has none, a monster and its defeat such as `ordinary monster 5 at (280, 288), defeat 1, tick 22`, with the tick when a duel ran, when none can be defeated, or the tuning's `progression.level_1_xp, monsters.ordinary.xp` when the bound runs out. Otherwise each unavailable skill gets its own diagnostic, such as `skill choice, Sweep, tick 1`, whose reason says which step failed and why. The fixtures `testdata/prog-pass.json`, the shipped tuning with level 1 at 50 XP, and `testdata/prog-fail.tmj`, the shipped map with the yard's three ordinary monsters moved to the spring, show a pass and a fail. |

A loader stops at the first problem in a file, so each `*.load` rule reports at
most one problem per file. Fix it and run again to see the next.

## The report

The report is indented JSON with a final newline. Its keys always come in the same
order, `checks` follows the order above, and `diagnostics` follows `checks`, so the
same files always give the same bytes. `diagnostics` is `[]` when every check
passes.

Each diagnostic has:

| Key | Meaning |
|---|---|
| `rule` | The rule that found the problem. |
| `file` | The file, as given by the flag, relative to `-root`. |
| `location` | Where in the file, when known: `line 3, column 22` for bad JSON in the tuning, a key such as `player.gravity` or two related keys such as `player.jump_speed, player.gravity`, a place in the map such as `layer "placements", object 4 (spawn)`, `spawn at (136, 288), tile (9, 15)`, a leg of the crossing such as `leg yard to spring, tick 1200, feet at (452, 276)`, a monster and a direction of damage such as `tough monster 8 at (720, 256), player to monster`, or a part of PROG-001 such as `skill choice, Sweep, tick 1`. `""` when the problem is about the whole file. |
| `reason` | What is wrong. |
| `fix` | How to fix it. |

A run with a broken value in the tuning and an unknown object class in the map:

```json
{
  "ok": false,
  "checks": [
    {
      "rule": "tuning.load",
      "status": "fail"
    },
    {
      "rule": "map.load",
      "status": "fail"
    },
    {
      "rule": "tuning.jump-lands",
      "status": "skip",
      "skipped_because": [
        "tuning.load"
      ]
    },
    {
      "rule": "map.spawn-room",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.load"
      ]
    },
    {
      "rule": "map.reach-001",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.load",
        "map.spawn-room"
      ]
    },
    {
      "rule": "combat.combat-001",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.load",
        "map.spawn-room"
      ]
    },
    {
      "rule": "progress.prog-001",
      "status": "skip",
      "skipped_because": [
        "tuning.load",
        "map.load",
        "map.spawn-room"
      ]
    }
  ],
  "diagnostics": [
    {
      "rule": "tuning.load",
      "file": "data/tuning.json",
      "location": "player.gravity",
      "reason": "is 0, want a whole number above 0",
      "fix": "Edit the file to match data/README.md: every key under \"player\" and \"monsters\" is a whole number above 0, and no key is missing or unknown."
    },
    {
      "rule": "map.load",
      "file": "data/maps/box-expedition.tmj",
      "location": "layer \"placements\", object 4 (player)",
      "reason": "unknown type; want spawn, monster, or area",
      "fix": "Open the map in Tiled, fix the named layer or object, and save; data/README.md lists the map's rules."
    }
  ]
}
```

## Add a check

Add a `Check` to `Checks` in `internal/gamelint`: a rule ID, the rules it needs,
and a function that returns its diagnostics. Put it after the checks it needs, and
read loaded data from `Inputs` instead of loading a file again.
