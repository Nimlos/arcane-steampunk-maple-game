# A playable Caelbridge trip · engineering proposal

The owner approved the [eight camera studies](brief.md). The [route](layout.json),
[encounters](gameplay.md), code changes and illustrated scenes still need review.
[Work proposals](work.json) are in dependency order. This document proposes
a reversible solo test. It records no new architecture or design decision.

## Keep the current expedition working

Launch the test explicitly, for example with
`ARCANE_EXPEDITION=caelbridge go run ./cmd/game`. Leave default startup,
rooms 1–3, studies, release captures and the pumping station alone. A route
scenario needs a matching explicit launch path in the test harness. The
new mode uses normal movement, menu ownership, combat, pause and restart.
Room shortcuts must never skip the crossing. Test initially in boxes.

| Option | Cost and evidence | Recommendation |
| --- | --- | --- |
| Add rooms to [playtest](../../../internal/playtest/) | Its three independent worlds and the room-indexed views in [traveller.go](../../../cmd/game/traveller.go) make it easy to compare art. Switching rooms bypasses exits and leaves character state in the previous room. | Keep these fixtures intact for regression. |
| Add a small, engine-independent `internal/expedition` session over [sim.World](../../../internal/sim/sim.go) | Eight mutable worlds cost memory, but preserve wounded enemies and clocks without designing a save format. A single active world steps at 60 Hz. | Prefer this for the test. Measure the live set and transition cost before broadening it. |
| Extend the [Tiled loader](../../../internal/level/level.go) globally | Its contract includes the yard, pipe and spring, a single spawn and solid terrain. Borrowing those names would assign unrelated meanings to city maps. | Compile route data into the same `level.Map` types as [room fixtures](../../../internal/playtest/rooms.go), with separate metadata for entrances. Revisit authoring format after the layout test. |

## Contracts to prove in boxes

1. **Map data.** Project the reviewed layout into strict, versioned per-map
   JSON under `data/routes/caelbridge/`, embedded through [data](../../../data/data.go).
   Keep the studio files out of the executable. Compare their approved fields
   with the runtime data in tests. Validate locally as maps arrive, then
   validate the complete graph at startup. Resolve every destination, inbound
   shore condition, arrival and recovery, including safe clearance for a
   24 × 48 body. Use feet centre in pixels, half-open terrain and patrol
   rectangles and 16 px cells. Keep the 306 px visible playfield separate
   from the tile grid. The 54 px trial HUD has no collision.
2. **Platforms.** Add optional one-way tops to `level.Map`. In
   `moveY` test a descending substep crossing a top with overlapping feet,
   taking the first surface reached. In `supported` require exact contact.
   Keep sides, upward movement, solid overlap queries and monster patrol
   support unchanged. Compare jump traces with [tuning](../../../data/tuning.json).
   The 72.19 px rise and 102.5 px same-height range predict feasibility.
   Only command runs can establish that both approaches and returns work.
3. **Actors.** Map each ordered marker ID to a species for drawing. Keep
   ordinary and tough as the existing tuning keys. Expand each patrol's
   centre limits by half the tuned body width once to create a full-height
   area. [patrol](../../../internal/sim/monster.go) insets it again.
   The Orchard pair shares one area and retains marker order for separation.
   Time attacks, XP, recoil and respawns in the simulation. Drive pose
   changes from confirmed state changes. A turn is a cue for the reversal.
   The ram has no charge. The moth has no body.
4. **Input.** Use held Up from the keyboard, d-pad and left stick after
   standard or native device translation. Route through [menu.Router](../../../internal/menu/router.go)
   and its [Gate](../../../internal/menu/gate.go) before a single session
   computes the edge. Match [replay](../../../internal/replay/replay.go).
   Consume Up while paused, choosing or docking until released. As a
   proposed tie-break, require the player to stand within the exit band
   on the floor before and after the active step. Reject a jump, contact
   shove or a respawn on that step. Resolve restart and defeat before travel.
   Never step the destination on the transfer tick.
5. **Session.** Move HP, protection, cooldown and `Progress` with the
   traveller. A simulation helper places the traveller at the arrival
   feet, recalculates support and clears swing, shove, velocity, pursuit
   and stale hit or reward events. Synchronize held actions across the
   boundary. Preserve the restart hold across travel and latch it after
   reset. Suppress combat in the five safe spaces. Preserve local monster
   state on exit, including respawn ticks. On contact defeat use the
   simulation's full-health result and recover in the plaza at x320. A
   fall uses the local spawn. A full restart recreates every map,
   discovery and voyage at station x144.
6. **Voyage.** Remember the boarding shore. Enter the cabin at elapsed
   zero. Advance only during active play, with a 180-step countdown and
   600-step crossing. Render arrival after step 780. A new Up press at
   the left door from step 781 goes to the opposite pier. Hold arrival
   indefinitely. Expose direction, phase and elapsed ticks to the view.
   Record visits and the grounded Reedbank vein once per run. Hold fares,
   harvesting, save data and the Commission interaction for later decisions.

## Camera and art delivery

Use one integer camera for collision overlays, traveller, bodies, exit cues
and [world HUD](../../../internal/hud/hud.go). Clamp X around the player
to the map ends, fix Y at zero and crop the world above the trial strip.
Verify the terminal at X 0, 160 and 320. Preserve the 954 px quay inside
960 px with six pixels of scenery at the right. At plate x576 the gold eye
at x880 must be in frame. A panorama proves the whole forked tail and clock
gap. The player sees portions while walking. In the cabin keep the deck
and furnishings still while the view through the windows follows the voyage.

The [combat HUD](../../../cmd/game/combathud.go) is a study. Use the live
world overlay and simple test cues. Coordinate future visible exit dots and
destination data with atlas #125. Keep #126 and #127 separate. The trip
can run without those systems. Preserve #163 → #146 → #147. Inspect the
delivered #146 adapter for reuse before wiring artwork. The 336 × 189
[Meridian study](../../../internal/scenestudy/scene.go) and its fixed
animations cannot stand in for these camera views.

For each integration, record the exact owner-approved assembly revision,
delivered file paths and digests, layer order, dimensions, origins, parallax
rounding, crop, animation tags and timing, actor slots and comparison
frames. Require approved creature deliveries where relevant. Check against
the studio reference at the same camera and tick. Pin the [traveller](../../../internal/travellerview/)
at the feet and creature anchors to their approved sheets. Use separate
species bindings in [creatureview](../../../internal/creatureview/).
A missing clip or a shifted anchor fails validation. Load deterministic
Pixelaite exports before use. Keep Lua, concept images and hand-painted
corrections out of the game. Preserve the box comparison on the same state.

## Order and evidence

- Review gameplay and layout before commissioning code. Start the data
  reader and input independently. Land collision after the map fields. Split map files by area.
  Merge adjacent changes to `sim`, the embed list and `cmd/game` in order
  or rebase and rerun their tests. The session, voyage and camera can be
  checked with fixtures before the eight-map executable is available.
- Run the focused Go tests on every change and [repository checks](../../../factory/checks.sh)
  before delivery. Replay both directions from the station without damage,
  then test failed jumps, defeat, skill choice, return during respawn,
  restart, held controls, disconnection and pause. Compare final state and
  named intermediate snapshots across repeated runs. Compare the Orchard run to the
  flat fixture at steps 164 and 176.
- Commission integration only against approved, delivered assemblies.
  Attach their exact references to the affected cards before filing.
  Use the existing visual review gates. #243 is a verification pilot.
  A pilot result cannot authorize a scene or skip a review.
- Keep the subjective controller session on the tracking epic. At handheld
  and docked sizes check the first exit, clock and open arch, time to
  look outside, safe return, hunt readability and ram jump in both
  directions. Repeat with the actual HUD and companion silhouettes.
  Record PC and available target hardware separately, including build,
  resolution, cold load, active memory, frame-time distribution and
  maximum transition hitch. Compare the same trip in boxes and art at
  the 60 Hz target. If memory or stalls dominate, measure adjacent-scene
  preloading before adopting a cache. Report untested hardware explicitly.
