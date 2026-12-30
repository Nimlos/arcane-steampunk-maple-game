# Do players have time to change their mind?

[Walk the layouts](walk.html) · [Layout investigation](../../docs/production/level-layout/README.md) · [Reed delta](../../docs/production/reed-delta/README.md)

A hunter who lands beside a patrol needs time to see it turn, stop or
choose a fight. Test that moment on the last bank of a familiar trail.
Then try a fork and a path which doubles back over itself. The proposals
are independent. No live map or tuning data changes.

## First walk

Open `walk.html` in a browser from disk. For a first visit, open the links
below before revealing the overview. Give only the goal, observe the first
turn, then ask what the player expected to happen. Note their first pause,
where they expected to land and how they responded to a miss.

| Start without hints | Goal | On a second visit |
| --- | --- | --- |
| [Reedbank A](walk.html#reedbank-blind) or [B](walk.html#early-blind) | Walk right off the last shelf and stop on the floor. | Switch banks. Do you still want to jump? |
| [Splitwater Levee](walk.html#splitwater-blind) | Find both outer exits. Come back by a different path. | Pick a side for five minutes of hunting. Where would you stand? |
| [Stillbend](walk.html#stillbend-blind) | Reach the spring and come back to the entrance. | At the break, where do you want to go this time? |

Walk with **←** and **→**, jump with **Space**, press **↑** at a blue
exit to end a walk. **P** pauses and **R** resets. Touch controls sit
under the player view on phones. Gold is the traveller, orange is a
patrol. A solid surface blocks from both sides. A green dotted top lets
you jump through. A tap starts one jump. Walk off an edge to descend.

Use **Start** to try another arrival. **Show map and examples** reveals
the route and camera frame. Turn on **Patrol limits** to see how far a
body can roam. Pick an example, then **Watch**, drag the slider or jump
to a labelled moment. **Step +1** advances a tick. **Take over** or
move to try your own response from that instant. **Reset** starts over
at the selected arrival. The two Reedbank tabs preserve the replay tick.

## What to compare

1. **[Reedbank Trail](walk.html#reedbank).** Select **Walk off and stop**
   and inspect **First hit**. Switch to B at the same tick. The last two
   shelves now bring the landing forward by 64 px. B hides the far 40 px
   of the patrol range from the starting mark but gives the walker time
   to pause. Try the 18 and 19 tick examples on B. The first stops without
   damage and the second gets hit. Jumping from the same mark cuts the
   margin to three ticks. The [patrol study](../../docs/production/level-layout/README.md#three-layout-reviews)
   varies the approach over the whole cycle. Now pick **Full trail** and
   compare **Jump press** with **Full patrol**. Can you tell where the
   patrol turns before stepping off? Check the climb on the way home.
2. **[Splitwater Levee](walk.html#splitwater).** Travel above a pair,
   then below two singles. Walking off the island always goes low.
   The safe path changes height. Returning on the opposite level should
   change which fights you see and choose. The [levee brief](../../docs/production/splitwater-levee/brief.md)
   measures the four approaches, both directions and five-minute hunts.
   This is the stronger repeat-hunt candidate if people choose both arms.
   Watch for a long wait after clearing the pair.
3. **[Stillbend](walk.html#stillbend).** See the goal overhead before you
   know the way up. Try **Miss the gap · try again**. Jump between **Miss**
   and **Retry** to see how much ground needs repeating. The fall gives a
   hunter a useful way down and costs an explorer ten seconds to retry.
   If a second climb feels like a chore, compare a continuous roof.
   The [spring brief](../../docs/production/stillbend/brief.md) also tests
   whether the lower path rewards staying in one place.

## Reproduce the checks

From the worktree root with the project's Go, Python and Chromium setup,
run the following. Substitute the main checkout's Python path as needed.

```sh
go run docs/production/level-layout/measure.go
go test -count=1 -v ./spikes/03-layout
../../.venv/bin/python spikes/03-layout/check.py --captures /tmp/arcane-delta-layout
```

The first command uses the actual expedition and copies its one-way
surfaces for alternatives. The other two read the same geometry and
input sequences embedded in [walk.html](walk.html). Positions are centre x
and feet y in pixels. Each replay leg gives direction, duration and any
one-based jump ticks on that leg. Reedbank waits 550 ticks before the
short descents so that the patrol is approaching.

The longer walks use the [trail replay](../../internal/expedition/testdata/reedbank.json).
Allow one idle tick, then the 993-tick outward walk. Return from the east
after 995 ticks of patrol movement, including the transfer tick. Inactive
grounds freeze. The 966-tick low return follows the existing inputs.
For a new high return, climb to the vein instead. B moves the first two
climbing jumps 26 ticks later, almost exactly matching the 64 px shift.
All six full walks reach the opposite exit without a hit. Discoveries
are local to each example.

- [Walk tests](walk_test.go) build isolated tile maps and use
  [the Go simulation](../../internal/sim/sim.go). They check arrivals,
  patrol limits, pause points, exits and the scripted routes.
- [Hunt tests](hunt_test.go) check stopping distances, reversals, missed
  inputs, drop landings and five minutes of combat with respawns.
  Combat runs in Go only.
- [Browser check](check.py) compares 13,813 frames across 25 examples
  with Go, including the initial states. It compares position, vertical
  velocity, support, hit count, protection, shove duration, discovery
  and each patrol's position, direction and pause. It exercises touch and
  keyboard controls, hidden hints, replay takeover and narrow screens.
  Use `--url` with a direct HTML preview URL to check a served copy.

The browser is a silent movement model at 60 ticks per second. It counts
contacts and applies knockback. It omits HP, defeat, attacks, persistent
discoveries, area transfers, overlays and sound. Matching replay states
does not cover every possible input. The two new plans use solid tiles
at more than one height. The [expedition loader](../../internal/expedition/maps.go)
would need a way to represent that before integration. Player judgement,
physical controller comfort and genuine repeat visits are still open.
