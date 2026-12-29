# Caelbridge gameplay handoff

The owner accepted the animated art for the eight-area solo study. Run
`make game` from the repository root to start at Central Station.
The ferry, three hunting grounds, three optional contracts and return trip
are playable. Progress lasts one run and caps at level 1. Press V to check
collision boxes. See the [controls and practice starts](playtest.md).

Both routes use [the same executable](../../../cmd/game/main.go).
`make caelbridge` explicitly selects the full trip. Use `make pump` for
the [pumping station](../../box-playtest.md) and its regression checks.
The headless guest also defaults to Central Station. To replay a file
from `scenarios/`, pass `-env ARCANE_EXPEDITION=pump` to the capture host.

An explicit `ARCANE_EXPEDITION` selects the route. Without one, a custom
`ARCANE_MAP` or any of `ARCANE_MOTION=1`, `ARCANE_TRAVELLER=1` and
`ARCANE_FRAMESTATS=1` selects the pumping station.

## Where to make a change

- **Terrain and travel.** [The route manifest](../../../data/routes/caelbridge/route.json)
  supplies room IDs and the start. [The loader](../../../internal/expedition/maps.go)
  builds the maps and checks each exit against its destination by ID.
  Keep [layout.json](layout.json) in sync for `TestRouteMatchesLayout`.
  [TestLoopRoute](../../../internal/expedition/route_test.go) checks the
  Landing–Orchard fork in test data only. See the [authoring rules](../../../data/README.md#caelbridge-route).
- **Map tab.** The [regional chart](../../../data/README.md#regional-chart)
  supplies markers, preview cameras and guidance. The [atlas](../../../internal/atlas/)
  combines the route exits with the current run’s visits and contract target.
  [Local maps](../../../data/README.md#local-maps) pair the route’s
  geometry with [paused scene illustrations](../../../cmd/game/expedition_local.go).
- **Simulation.** [Session.Step](../../../internal/expedition/session.go)
  advances only the current `sim.World` at 60 Hz. Inactive hunts freeze.
  [World.Arrive](../../../internal/sim/sim.go) carries progress, bindings and
  mana across maps. The [contract handlers](../../../internal/expedition/contract.go)
  use confirmed kills and the run’s [Journal](../../../internal/quest/).
- **Animation.** Each `docs/art/scenes/expedition-<id>/scene.json` places
  [Pixelaite layers](../../art/studies/) and selects clips. See the
  [station example](../../art/scenes/expedition-station/scene.json).
  [Scene placement](../../../internal/scenestudy/place.go) handles parallax
  and timing. [expedition_art.go](../../../cmd/game/expedition_art.go)
  drives the Traveller’s Spring run, creatures, speakers and sluice wheel.
  Keep hit and interaction decisions in the simulation.
- **Live HUD.** [The expedition view](../../../cmd/game/expedition_view.go)
  draws the [console](../../../cmd/game/expedition_console.go) from the current
  world. The [compass](../../../cmd/game/expedition_navigation.go) and
  [minimap](../../../cmd/game/expedition_minimap.go) use the route’s exits.
  [Action prompts](../../../cmd/game/expedition_actions.go) follow the last
  device and the learned skill. The square icons are controls. The live
  layout has no item slots or sample buffs.
- **Tracked contracts.** [Seals](../../../cmd/game/expedition_seals.go)
  and [Journal shortcuts](../../../cmd/game/expedition_shortcut.go) share
  the run’s tracker slots. [Trip settings](../../../internal/menu/reference.go)
  control the minimap and tracker independently. See the
  [in-game checks](playtest.md#read-the-live-hud).

[Engineering](engineering.md), [gameplay](gameplay.md) and the [work list](work.json)
are pre-implementation proposals. Skip work already built. The proposed
120-tick cooldown is obsolete. [Current tuning](../../../data/tuning.json)
charges 8 MP for Heavy Strike and 6 MP for Sweep. A fresh press after
[swing recovery](../../design/combat.md#mana-and-attack-recovery) starts
another attack with enough MP. The live Skills screen calls Sweep **Palm Wave**.

## Live Skills

Run `make reedbank` to [learn and bind a skill](playtest.md#learn-and-bind-a-skill)
after three Dewclaws. The [Skills tab](../../../internal/menu/live.go) and
[field prompt](../../../cmd/game/expedition_choice.go) both call
[World.Learn](../../../internal/sim/skill.go). Confirming spends the run’s
one point and closes any pending field choice. Cancelling keeps the point.

[Startup](../../../cmd/game/main.go) calls `UseLiveJournal` and
`UseExpedition`. Skills reads `g.route.World` on demand because travel
and restart can replace the active world. The
[preview](../../../internal/menu/skillscreen.go) animates while the
[menu gate](../../../internal/menu/gate.go) pauses combat, patrols and
mana recovery. Inventory, Professions and Social remain
[reference pages](../../../cmd/game/expedition_reference.go).

The [binding trial](../../ui/behaviour.md#skills-and-bindings) lets the
player assign one of nine trigger combinations to the learned attack.
[World.BindLocked](../../../internal/sim/chord.go) blocks edits during a
swing, hit recovery or pursuit. Travel and defeat keep the binding.
Restart clears it and restores the chosen start’s skills and Journal.

## Loop traversal tests

Run [`make loop`](playtest.md#try-the-loop) to try the optional circuit
from Central Station. The [build overlay](../../../internal/expedition/testdata/loop/overlay.json)
substitutes two room files for this command alone. The regular expedition,
practice starts, level 1 cap and reviewed layout stay unchanged.

Run `go test -count=1 -run TestLoop ./internal/expedition` from the
worktree root. These tests add a direct path between Glasswater Landing
and Bellfruit Orchard. The regular expedition still goes through Reedbank.

Both trips start at Central Station with the
[outward replay](../../../internal/expedition/testdata/outward.json).
Continue from the named snapshot in the same session.

| Stop the outward replay at | Continue with | Path back to Landing |
| --- | --- | --- |
| `orchard` | [home.json](../../../internal/expedition/testdata/loop/home.json) | Take the shortcut after visiting Reedbank. |
| `landing` | [reverse.json](../../../internal/expedition/testdata/loop/reverse.json) | Take the shortcut first, then return through Reedbank. |

The [map test](../../../internal/expedition/loop_atlas_test.go) pauses
at the orchard entrance. Both places have been visited. The path appears
on the regional chart only after crossing it. Holding Up while closing
Local must leave the traveller in the orchard until a fresh press.

**Three exits.** On the first visit to the pier, compare **East exit 1**
at x432 and **East exit 2** at x592 on Local. Both destinations stay
unknown. After returning from Reedbank in the reverse replay, the
traveller stands at x544. The [compass](../../../cmd/game/expedition_navigation.go)
should point left to Orchard and right to Reedbank. The ferry remains
on the minimap and Local. Check both exit orders and a hidden return with
`go test -run 'TestNavigationForks|TestLoopLocalExits' ./cmd/game ./internal/expedition`.

### Replay with a simulated controller

The [controller test](../../../internal/expedition/loop_controller_test.go)
combines the walks above with both sailings and menu input. Each capture
starts at the terminal to fit the driver's 3,600-tick limit. Both finish
on the quay with full health at level 0. The station approach is covered
by `TestLoopCircuits`.

Run these commands from the worktree root on Linux. Keep frames outside
the checkout.

```sh
out=$(mktemp -d)
go test -count=1 -run '^TestLoopController$' ./internal/expedition -args -loop-out "$out"
go build -overlay internal/expedition/testdata/loop/overlay.json \
  -tags ebitenginevmguest -o "$out/game" ./cmd/game
(cd factory/capture && go build -o "$out/host" .)
for trip in home reverse
do
  xvfb-run -a "$out/host" -env ARCANE_EXPEDITION=terminal \
    -scenario "$out/$trip.json" -out "$out/$trip" -sock "$out/s" -- "$out/game"
done
```

Compare `fork` and `crossed` for the entrances. Compare `arrival-chart`,
`before-chart` and `after-chart` for the new line. Check both Local previews
and the World marker. The `landing` and `terminal` groups show the same
cabin door before and after docking. Repeat at 1280 × 720 by setting
`screen` in the exported scenarios to `[1280,720]`.

## Discovery reload proof

Run the [two-traveller test](../../../internal/expedition/loop_reload_test.go)
and [damaged record checks](../../../internal/expedition/discovery_reload_test.go)
from the repository root.

```sh
go test -count=1 -run 'TestLoopDiscoveryReload|TestInvalidDiscovery' ./internal/expedition
```

The test writes a temporary version 1 file for each traveller. It stores
visited room IDs, directed crossings and the Reedbank vein flag. The
atlas rebuilds its lines and station access follows visits. The menu
cursor, ferry clock and departure shore stay out of the record.

Traveller A finds the vein, takes the secret orchard path to Landing and
saves aboard the return ferry. A new process reads the file at Central
Station with the room order reversed. Compare seven visits, the same
regional lines, the discovered orchard door and the still-hidden return
on the pier. Traveller B has just one visit and no crossings. An invalid
record must leave an ongoing voyage intact.

The storage code compiles only in tests. Both `make game` and `make loop`
still clear the run on restart. Before enabling saves, decide how to
identify characters, where each platform stores files, when to save,
where to resume and how to migrate removed IDs. Quests, progression and
discovery need a consistent resume point.

## Verify

Run from the worktree root. On headless Linux prefix each command with
`xvfb-run -a`.

```sh
go test -count=1 ./internal/atlas ./internal/expedition ./internal/menu ./internal/sim \
  ./internal/skillscreen ./internal/scenestudy ./internal/combathud ./cmd/game
make check
bash ../../factory/checks.sh
```

Keep `TestRoundTrip`, `TestHuntAndRecover` and `TestCaelbridgeContractChain`
passing. The [Skills tests](../../../internal/menu/caelbridge_skills_test.go)
cover pausing, a pending field choice, clearing and moving bindings after
travel, and practice restarts. [TestCaelbridgeSkillsReplay](../../../internal/menu/caelbridge_replay_test.go)
drives the menu and route with simulated controller input from the
[Reedbank replay](../../../internal/expedition/testdata/skills.json).

[Physical controller and Switch checks](playtest.md#verify-the-build)
remain open, as do gameplay balance, permanent rewards and saves.
[Movement, combat and music](../../audio/playback.md) play by default.
Founders’ Plaza and Reedbank Trail each have their own loop.
Station ambience starts off.
