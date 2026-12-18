# Glasswater in the expedition

The expedition room draws the owner-approved Glasswater station scene
([definition](art/scenes/glasswater-station/scene.json), approved in #163) behind
the live traveller and monsters. The grey boxes (the default look) and the playtest
HUD are unchanged.

## Looks

`V` cycles the look. The grey box look draws the grey terrain as before. The traveller
look draws the scene's sky, banks, water, terrain, bridge and props, then the monsters
and the traveller. The collision look adds, over the same art:

- magenta lines where a solid tile meets open space, the collision the simulation uses;
- a cyan cross at the feet anchor of the traveller and of every monster, the point the
  simulation treats as their feet;
- the monsters' collision boxes and the traveller's box, as before.

The scene's own traveller and Dewclaw layers are skipped, since the game draws them
from the simulation. The scene shows only in the expedition, and only on the shipped
1280x368 map; the platform and arena rooms and a map loaded with `ARCANE_MAP` keep the
grey terrain. Layer placement and animation (parallax, camera Y, loops from
`internal/glasswater`) read the camera and the tick count and change no simulation
state.

## Routes in both looks

`go test ./internal/glasswater -run Routes -v` replays the level 0 evasion route
(`internal/glasswater/testdata/evasion.json`, recorded from the route test in
`internal/replay`) and the training route (the commands of
`scenarios/skill-sweep-spring.json` up to its spring snapshots) twice, once with
nothing drawn and once building the camera frame and placing every scene layer each
tick. The two worlds must be identical on every tick, and both routes must end in the
spring.

## Measuring frame time and allocations

Run the game from a checkout on the machine to measure, with the traveller look on:

```sh
ARCANE_FRAMESTATS=1 ARCANE_TRAVELLER=1 go run ./cmd/game 2>framestats.log
```

It logs the OS and architecture, the Go version and the build's revision once, then,
every 120 expedition ticks, the average and worst time of drawing the scene and the heap
allocations per frame. Pan to camera X 0, 304 and 640 and record a window at each.

For the packaged Mac build, run `make macos` from the checkout, copy the folder it
prints away from the checkout, and start the binary from there with the same variables.
The binary reads everything it draws from its embedded files, so it needs no checkout.

## Measurements

Headless placement cost, recorded with `go test ./internal/glasswater -run xxx
-bench Place -benchtime 200000x` (Intel i7-13700K, linux/amd64, Go 1.27.5, revision
9dc3600). This times only the scene placement step, not drawing:

| Camera X | ns/op | Allocs/frame |
|---|---|---|
| 0 | 127.9 | 0 |
| 304 | 99.7 | 0 |
| 640 | 106.3 | 0 |

Draw frame times with a GPU and the packaged Mac build are not recorded: the card
was built on a machine with no GPU, window server or Mac. Run the game with
`ARCANE_FRAMESTATS=1` on the Mac and fill this table in.

| Machine | Revision | Camera X | Avg draw (us) | Max draw (us) | Allocs/frame |
|---|---|---|---|---|---|
| _not recorded_ | | 0 / 304 / 640 | | | |
