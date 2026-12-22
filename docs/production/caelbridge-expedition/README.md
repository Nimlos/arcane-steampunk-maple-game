# Caelbridge gameplay handoff

The owner accepted the animated art for the eight-area solo study. Run
`make caelbridge` from the repository root to start at Central Station.
The ferry, three hunting grounds, three optional contracts and return trip
are playable. Progress lasts one run and caps at level 1. Press V to check
collision boxes. See the [controls and practice starts](playtest.md).

`make game` still launches the [pumping station](../../box-playtest.md)
by default. Both modes use [the same executable](../../../cmd/game/main.go).
Keep the pumping station as a regression check.

## Where to make a change

- **Terrain and travel.** [Route files](../../../data/routes/caelbridge/)
  define spawns, exits, landmarks, shelves and patrols. [The loader](../../../internal/expedition/maps.go)
  builds each map. Keep [layout.json](layout.json) in sync for `TestRouteMatchesLayout`.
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

[Engineering](engineering.md), [gameplay](gameplay.md) and the [work list](work.json)
are pre-implementation proposals. Skip work already built. The proposed
120-tick cooldown is obsolete. [Current tuning](../../../data/tuning.json)
charges 8 MP for Heavy Strike and 6 MP for Sweep. A fresh press after
[swing recovery](../../design/combat.md#mana-and-attack-recovery) starts
another attack with enough MP. The live Skills screen calls Sweep **Palm Wave**.

## Suggested first change · let players learn and bind from Skills

Caelbridge’s [reference pages](../../../cmd/game/expedition_reference.go)
show Inventory, Skills, Professions and Social as read-only. Players learn
through the field prompt. The Journal, map and trip settings already work.

Reuse the pumping station’s [live Skills adapter](../../../internal/menu/live.go).
Alongside `UseLiveJournal` in the Caelbridge startup path, call
`mm.UseExpedition(func() *sim.World { return g.route.World })`. Resolve the
world on every call because travel and restart change it. For live Skills,
exclude tab 2 from [ReferenceActive](../../../internal/menu/reference.go)
and resume [stepPreview](../../../internal/menu/menu.go). Preserve the other
tabs and the field prompt.

Extend the [menu tests](../../../internal/menu/live_test.go) with a real
[route session](../../../internal/expedition/session_test.go).

1. Run `make reedbank`. Three Dewclaws earn 30 XP and one skill point.
   Cancel spends nothing. Learning through the menu or field prompt spends
   the point exactly once.
2. Bind outside combat. Check the HUD prompt and charge MP once per swing.
   Hold the skill button while closing the menu or leaving the pier.
   Verify it fires only on a fresh press. Pausing freezes patrols and mana
   recovery.
3. Travel and defeat preserve the learned skill and binding. Restart restores
   the chosen start’s loadout and Journal. Check both keyboard and controller.

## Verify

Run from the worktree root. On headless Linux prefix the last two commands
with `xvfb-run -a`.

```sh
go test -count=1 ./internal/expedition ./internal/menu ./internal/sim ./internal/scenestudy
make check
bash ../../factory/checks.sh
```

Keep `TestRoundTrip`, `TestHuntAndRecover` and `TestCaelbridgeContractChain`
passing. [Physical controller and Switch checks](playtest.md#verify-the-build)
remain open, as do gameplay balance, permanent rewards and saves.
Station sound starts off. Further audio work is deferred.
