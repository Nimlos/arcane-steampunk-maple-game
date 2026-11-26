# gamelint: deterministic gameplay rules

Status: ready for approval. Date: 2026-11-26.

## Intent

The game is built by a software factory: subagents write maps, enemies, classes, and code
from specs. Subagents need a way to know, without human judgment, whether their output
breaks the game. `gamelint` is that check. It runs a catalog of deterministic rules over
the game's data and reports every failure in a form a subagent can act on.

This covers tier 1 of the game flow rules in `docs/pre-production.md`: gameplay
correctness. Tier 2 (art and motion) and tier 3 (fun) are out of scope.

## Goals

- One command, `go run ./cmd/gamelint`, that checks all game data and exits non-zero on
  any error.
- A JSON report a subagent can read: which rule failed, where, why, and how to fix it.
- Rules that use the game's own code. The reachability rule runs the real physics. The
  combat rules read data through the game's own loaders.
- The same input always gives the same report, byte for byte.
- Each rule proves itself with a passing and a failing fixture.

## Non-goals

- Judging fun, balance feel, or art quality.
- Fixing problems automatically.
- Generating maps or content.
- Checking runtime behavior that needs rendering (golden images are a separate tool).

## Anti-goals

- **A checker that drifts from the game.** If the rules use their own copy of the jump
  physics or the damage formula, they pass content the game cannot play. Every rule must
  call the game's code, never re-implement it.
- **Rules nobody can act on.** A failure without a location and a fix hint costs a
  subagent a round of guessing.
- **Flaky rules.** A rule that passes and fails on the same input is worse than no rule.

## Constraints

- Go, in the main game module. Pinned Go version in `go.mod`.
- Game logic packages (`physics`, `data`, `combat`) must not import Ebitengine. The linter,
  tests, and a future server run headless. This is a hard rule for the whole codebase.
- All logic runs in integer ticks at 60 ticks per second. Positions are integers in
  sub-pixel units (1 px = 16 units), so physics has no floating point drift.
- A full run over the first playable's data finishes in under 10 seconds on a laptop.

## Approaches considered

| Approach | Trade-off | Verdict |
|---|---|---|
| Go lint tool that imports the game's packages | Rules are Go code, so a new rule means writing Go | **Chosen** |
| Declarative rule files (JSON Schema, CUE) | Good for data shape, cannot express reachability or simulation | Used only as the first pass for data shape |
| Plain `go test` functions | Simplest, but output is test logs, not a structured report | Rejected |

The project owner picked the Go lint tool, with JSON Schema as a cheap first pass for the
shape of data files.

## Design

### Packages

```text
cmd/gamelint/        CLI: load everything, run rules, print the report
internal/physics/    tick-based movement: walk, jump, fall, climb, abilities
internal/data/       loaders and types for maps, enemies, classes, skills, items
internal/combat/     damage formula, time-to-kill
internal/lint/       rule registry, report types, the rules themselves
data/                game data (maps, enemies, classes, skills, items, balance.yaml)
schemas/             JSON Schema per data file type
testdata/lint/       fixtures per rule: <RULE-ID>/pass/ and <RULE-ID>/fail/
```

The game (`cmd/game`) imports the same `physics`, `data`, and `combat` packages.

### Rule shape

```go
type Rule struct {
    ID        string   // "MAP-REACH-001"
    Severity  Severity // Error or Warning
    Statement string   // one line: what must be true
    Hint      string   // one line: the usual fix
    Check     func(*World) []Finding
}

type Finding struct {
    Rule     string   `json:"rule"`
    Severity string   `json:"severity"`
    File     string   `json:"file"`
    Location Location `json:"location"` // map ID plus x, y in px, or a data path like enemies/rustling.hp
    Message  string   `json:"message"`  // specific: names the thing and the numbers
    Hint     string   `json:"hint"`
}
```

`World` holds every loaded data file. Rules are pure functions of `World` and must not
read files, the clock, or global random state.

### CLI

- `gamelint` checks everything, prints a human summary, exits 1 on any error.
- `gamelint --json` prints the report as JSON, sorted by rule, then file, then location.
- `gamelint --rule MAP-REACH-001` runs one rule.
- `gamelint --map harbor_01` limits map rules to one map.
- `gamelint rules` prints the catalog (ID, severity, statement, hint) as Markdown. The
  catalog lives in code only, and this command is how docs and subagents read it.

### Data shape pass

Before any rule runs, every data file is validated against its JSON Schema in `schemas/`.
A schema failure is reported as rule `DATA-SCHEMA-001` and stops the run, because later
rules assume valid data.

### Maps

Maps are authored in [Tiled](https://www.mapeditor.org/) and saved as JSON (`.tmj`). Tiled
lets a person edit maps visually, and agents can write the JSON directly.

- A tile layer `solid` for full blocks and a tile layer `platform` for one-way platforms.
- An object layer `objects` with typed objects: `spawn` (player start), `portal` (with a
  target map and portal), `ladder` and `rope` (vertical rectangles), `npc`, `mob_spawn`
  (with an enemy ID), and `poi` (any extra point that must be reachable).
- Map properties: `id`, `name`, `level_min`, `level_max`.

### Movement and reachability

`internal/physics` defines one character body and a step function:

```go
func Step(b Body, in Input, abilities Abilities, m *Collision) Body
```

Constants (speed, gravity, jump impulse, max fall speed) live in `data/movement.yaml`. The
game and the linter both read them.

`Abilities` is a set of movement skills. The v1 set is walk, jump, climb (ladders and
ropes), drop through platforms, double jump, and a short horizontal blink. Each one is a
flag plus its own constants. Every class lists its movement abilities in its data file, so
the linter can check each class on its own.

**The reachability rule** works on standing states:

1. Find every standable position: each tile column of every `solid` or `platform` top
   with headroom for the body, plus each ladder and rope.
2. From each standable position, run a fixed set of input scripts through `Step` until the
   body lands or a tick limit passes: walk off each edge, jump with left, right, or no
   direction, jump and use each ability at each possible tick, climb up and down, drop
   through, and enter a portal.
3. Each landing adds an edge to a graph. Portals add edges to other maps.
4. Build one graph per class, with that class's abilities, and one graph with every
   ability enabled.
5. Run breadth-first search from the player spawn on each graph.

The input scripts are fixed and ordered, so the graph and the report are deterministic.

### Rule catalog v1

Numbers in rules come from `data/balance.yaml`, so tuning a number never changes rule code.

**Maps**

| ID | Rule |
|---|---|
| `MAP-REACH-001` | Every standable position, ladder, rope, and object is reachable from the spawn with every ability enabled. Report each unreachable object, and unreachable surfaces grouped as runs of tiles. |
| `MAP-REACH-002` | For every class: every position that class can reach can also reach a portal or the spawn again. No traps. |
| `MAP-REACH-003` | Every required object is reachable by every class with its own abilities. Required objects: the spawn, portals, NPCs, mob spawns, and any `poi` without `optional: true`. |
| `MAP-REACH-004` | Warning: positions and optional objects that only some classes reach, listed with the classes that reach them and the classes that do not. |
| `MAP-PORTAL-001` | Every portal targets a map and portal that exist, and the target portal leads back, unless the portal has `one_way: true`. |
| `MAP-SPAWN-001` | Every map has exactly one player spawn, on a standable position. |
| `MAP-MOB-001` | Every mob spawn names an enemy that exists, and the enemy's body fits where it stands. |
| `MAP-MOB-002` | Every mob spawn's enemy level is inside the map's level range, plus or minus a margin from `balance.yaml`. |

**Combat**

| ID | Rule |
|---|---|
| `COMBAT-TAKE-001` | Every enemy takes more than 0 damage from the basic attack of every class at the enemy's level. |
| `COMBAT-DEAL-001` | Every enemy deals more than 0 damage to a player of its level, by contact or by an attack. An enemy marked `passive: true` must still deal contact damage. |
| `COMBAT-TTK-001` | Normal enemies: time to defeat, with each class's best skill at the enemy's level, is inside the bounds in `balance.yaml`. |
| `COMBAT-TTK-002` | Bosses: the same, with separate bounds. |
| `COMBAT-REACH-001` | Every enemy with a ranged or melee attack can reach a position where the player can stand on its map. |

**Progression**

| ID | Rule |
|---|---|
| `PROG-XP-001` | The experience needed per level strictly increases. |
| `PROG-XP-002` | Minutes to reach each level band, from the enemies on maps in that band, are inside `balance.yaml` bounds. |
| `PROG-SKILL-001` | Every skill can be unlocked by at least one class at or below the level cap. |
| `PROG-SKILL-002` | Skill prerequisites have no cycles. |
| `PROG-CLASS-001` | Every class has an attack skill at level 1. |

**Data references**

| ID | Rule |
|---|---|
| `DATA-SCHEMA-001` | Every data file matches its schema. |
| `DATA-REF-001` | Every ID reference (item, enemy, skill, class, map, NPC) resolves. |
| `DATA-REF-002` | Warning: every defined item, enemy, and skill is used somewhere. |
| `DATA-DROP-001` | Drop chances are between 0 and 1, and every boss drops at least one item. |

### Fixtures and tests

Each rule has `testdata/lint/<RULE-ID>/pass/` and `fail/`. A Go test runs the rule on both
and asserts zero findings for `pass` and the expected findings for `fail` (stored as
`expected.json`). A rule does not merge without both fixtures.

A second test runs `gamelint --json` twice over `data/` and asserts identical output.

### How subagents use it

- The project `CLAUDE.md` says: run `gamelint --json` before reporting work as done, and
  fix every error.
- A failing finding carries the file, the location, and the hint, so the subagent fixes
  it without asking.
- `gamelint rules` gives a subagent the full catalog when it plans a map or an enemy.

## Decisions

From the project owner:

- Three tiers of rules. This design covers tier 1 only.
- The Go lint tool, with JSON Schema for data shape.
- Every place on a map must be reachable with all movement abilities unlocked.
- Every enemy must be able to take damage and deal damage.
- Movement abilities for v1: walk, jump, climb ladders and ropes, drop through platforms,
  double jump, and a short blink.
- Every class must reach everything needed to progress (spawn, portals, NPCs, mob spawns).
  Optional spots may need a class-specific ability and show up as warnings.

Calls made in this design, open to change:

- Maps in Tiled JSON.
- Sub-pixel integer positions, 16 units per pixel.
- Logic packages never import Ebitengine.
- Tuning numbers in `data/balance.yaml`, rule logic in code.
- Passive enemies still deal contact damage.
- Portals are two-way unless marked `one_way: true`, for drops into hidden areas.
- An ASCII map format (`#` solid, `=` platform, `H` ladder, and so on) with a converter to
  Tiled JSON. Map fixtures and quick test maps are written in ASCII so they stay reviewable.

## Left to the builder

- The Go module path.
- The JSON Schema library.
- Exact input scripts for reachability, as long as they are fixed and ordered.
- The first numbers in `balance.yaml`. Placeholder bounds are fine. Tuning comes from
  playtests.
- Minimal placeholder data: one map, two enemies, one boss, and two classes, enough to
  exercise every rule.
