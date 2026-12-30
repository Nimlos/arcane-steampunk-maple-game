# Pools in the ferns · N08 · H3

The owner selected [concept 01](../../art/targets/pools-in-the-ferns-v1.png)
for the first environment pass on 29 December 2026. The original 640 × 360
clearing in the [Waterfall forest](../waterfall-forest/brief.md) forms
the third view in a proposed six-screen walk. The pixel composition and
route now have a [game playtest](#game-playtest). Permanent world links,
levels and encounters remain open. Keep this study free of monsters. Check the
[Monster Library](../monster-library/) for reuse before commissioning
any for H3.

## What should two friends see?

Come from the nursery side and regroup in the dry shade at the arch.
Watch a heavy leaf fill, sag, tip and spring back. Friends can take
neighbouring pools or sweep them together. From the cliff side, look
past the double curl for the open shelter. Keep the whole strip dry.
The spills land behind it and the player never needs to time a crossing.
Keep a turnback before the loose stones on the cliff approach.

Cover the map, mute sound and let every cup run dry. Can two friends
still name the same meeting spot? Check the high curl over the root,
the broad fan with the low spiral and the little rim beside twin curls.
Try the 48 px Traveller on the grass at y260 with the lower 54 px behind
the HUD. The walking study uses that line for landings.

## Audio

Carry the forest pulse past the nursery in both directions. Let overhead
drips replace the distant spray in the shelter. Open the spray again
towards the cliff and keep the pulse running when someone turns back.
Reuse the dry grass step, takeoff and landing on the entire bank. The
water below the path gives a low current, with no foot splashes.

A thin high spill, the broad cup and the low spring take turns. Trigger
a soft splash on contact with the back stream and leave space between
impacts. Vary the small droplets on repeat visits. Keep hit and damage
cues distinct above the water. Check the turnback by ear and try another
pass with the music muted. These are sound proposals for a later mix.

## Six-screen walk · 30 December 2026

The [route](route.json) spans 3,840 × 360 px with a scrolling 640 × 360
camera. Check whether two players could split up, recognise where they
are and find one another again. The preview has one controllable Traveller.

| Camera x | Place | What to look for |
| ---: | --- | --- |
| 0 | Root shelter | Start on the nursery side. Try the three low branches or stay in the shade. |
| 640 | Lower pools | Follow the smaller spills into the clearing. On the way back, look for the root above the last branch. |
| 1,280 | Central clearing | Regroup at the three cups from the first study. |
| 1,920 | Upper canopy | Follow five branches up and down. A missed jump returns you to the dry bank. |
| 2,560 | Deep pools | The giant basin marks the end of the climb and points back to it from the east. |
| 3,200 | Waterfall crossing | Take the dry bridge from x3328 to x3712. Turn back on the far bank before the cliff. |

The eight one-way ledges are 144 px wide with 32 px gaps. Each ascent
is 32 or 48 px. The highest landing at y132 is 128 px above the bank.
The preview reads the Traveller's dimensions, speed, jump and gravity
from the game tuning. Check each climb from both directions, then walk
the whole bank without jumping. Try it once before using **Show ledges**.
The endpoints are for review. World exits and combat space still need
a gameplay pass.

The route reuses all 47 environment pieces in the clearing and adds
[six studies](../../art/studies/fern-route/). The trunk carries the roots
out of the original frame. A curved brace supports each mossy ledge.
The hanging fern sways every 2.4 seconds. The waterfall loops every
1.2 seconds behind the plank bridge. The giant basin reuses the broad
cup and its spill together at 183% scale.

For the later audio pass, let the root muffle the falls and bring out
the overhead drops. Give the mossy landings a soft rustle and change
grass steps to timber on the bridge. Bring the falls forward at the
crossing, leaving room for hit cues. Reverse these changes on the way
back without restarting the music or synchronising all the drips. The
current walk is silent.

### Rebuild and check

From the worktree root, run the following with Chromium installed.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
"$main/.venv/bin/python" docs/production/fern-pools/study.py /tmp/fern-route.html
"$main/.venv/bin/python" docs/production/fern-pools/check.py /tmp/fern-route.html
```

On the [private desk](../art-previews.md), publish the standalone HTML
under `n08-h3-fern-pools-route` with a cover from the walk. Then run
`tools/art/review world` to update **Walk the route** on H3. The original
scene viewer remains available for checking individual layers.

## Game playtest

Run `make ferns` from the repository root or set `ARCANE_EXPEDITION=ferns`
when launching the development game. This starts the Traveller at the
shelter. Walk right to the waterfall. Use the arrow keys and Space or
the stick and bottom face button. Try the branches, drop to the bank
and return on foot. Can you follow the Traveller against the foliage
and see which branches are safe to land on?

Tap Up on the plate at x48 to visit Glasswater Landing. The middle
plate at x432 on the pier brings you back. Hold R or Start for one second
to restart at the shelter. Open Map to see the test connection on the
Glasswater chart. Local shows the six landmarks. World marks the actual
location in N08. The temporary passage exists only in this run. Keep both
forest crossings, the return to the nursery and the boss branch open for
later route integration. No monsters, contracts or area audio were added.

The [native room](../../../data/routes/fern-pools.json) and
[scene layers](../../art/scenes/fern-pools/game.json) come from the same
layout as the studio walk. The 16 px terrain grid places the bank at y256,
four pixels above the study. The five upper branches move eight pixels
right together with their supports. The Traveller has a one-pixel warm
edge here to stand out against the roots. The collision body is unchanged.

After changing the study, use the same environment as **Rebuild and check**
above. Run the exporter without `--check` to regenerate the two game files.

```sh
"$main/.venv/bin/python" docs/production/fern-pools/game.py --check
go test ./internal/expedition ./internal/scenestudy ./internal/atlas ./cmd/game
python3 tools/play/orchard.py --start ferns /tmp/fern-pools.html
```

Open the saved HTML in a desktop browser for offline play. For a private
desk download, add `--desk-cover` with a current game capture, publish the
result under `n08-h3-fern-pools-game` and refresh `tools/art/review world`.
The **Game playtest** link downloads a copy to run locally. **Walk the route**
continues to open the guided studio walk.
