# Veyra

[Playtest brief](../../../production/veyra/brief.md#first-playable-street) ·
[Approved camera](../../targets/veyra-v3.png) ·
[Layer order](scene.json) · [Room](../../../../data/world/city-n07.room.json)

Start with `make world START=city-n07`. The middle view at camera x1280
looks across the waterfalls. Edda stands on stone. The porter waits on
brass. The apple crate hangs over the join between them. Start walking
while the wheels are still turning.

## What lines up

The five 640 × 360 views share a walking edge at y256. Keep the 50
visible rows below that edge open to the drop. The HUD begins at y306.
The [daylight sky](../../studies/veyra-heights/) moves at 20% of camera
speed, the [falls](../../studies/veyra-cataracts/) at 40% and the
[courier bridge](../../studies/veyra-bridge/) at 80%. The street,
buildings, machinery and skywalks travel with the player's feet.

The [map registry](../../../production/world-map/art.json) owns the
eight gate positions. Keep the [domes](../../studies/veyra-gate/)
centred above them. Match the top edge of each [skywalk](../../studies/veyra-walk/)
to a one-way landing in the room. The high bridge is part of the view.
The [runners](../../studies/veyra-runner/) plant their feet at y147.

The market borrows the floating ledges from Floating Stones, the barge
from Behind Falls and passengers from Caelbridge. Use the approved
painting for comparison. The only images in the level are pixel studies.

## A delivery

The [game](../../../../cmd/game/market.go) draws the scene and the
local map from the same clock. A signal starts a local 384-tick cycle
at 60 Hz. The [winder](../../studies/veyra-winder/) and the traffic
above carry on. The layer viewer plays the strips independently.
Check the hand, wheels and [lock](../../studies/veyra-platform/)
together in the game.

| Tick | Look for |
| ---: | --- |
| 0 | [Edda](../../studies/veyra-edda/) turns towards the cart. The [porter](../../studies/veyra-porter/) starts pushing before the platform has settled. |
| 48 | The leading wheel reaches x1664 and the platform levels. |
| 72 | Edda's cuff lights up. The lock seats between the wheels as the [crate](../../studies/veyra-apples/) touches the [cart](../../studies/veyra-cart/) at y232. |
| 96 | The second wheel rolls onto stone. The [claw](../../studies/veyra-claw/) clears the fruit. |
| 192 | A second cart approaches from the kite road. Look below the claw for the next load. |
| 384 | The new porter waits on the raised lip. Another signal can start. |

In the crowd check, four Travellers stood west of the cart with their
feet at screen x182, 222, 266 and 320 at the lock. In a second pass the
group spread across the deck. Legs could hide a wheel. The raised hand,
the top of the crate and the lock below the curb stayed visible.

## The tea lift

At x960 a fresh **Up** starts the [tray](../../studies/veyra-tray/).
The [ride](../../../../internal/expedition/tea.go) takes 96 ticks
from street level to the upper landing at y128. The tray waits there
for 60 ticks as the [seller](../../studies/veyra-server/) changes the cup
and takes another 96 to descend. The upper landing stays under the
Traveller. The lift and the delivery can run at the same time.

## Replay the walks

From the worktree root on Linux, put all captures and the private
download outside the repository. Use the project Python environment.

```sh
d="$(mktemp -d)"
(cd factory/capture && go build -o "$d/host" .)
go build -tags ebitenginevmguest -o "$d/game" ./cmd/game
for walk in roundtrip capture climb ride seedfall; do
  start=world/city-n07
  if [ "$walk" = roundtrip ]; then start=; fi
  xvfb-run -a "$d/host" -scenario "docs/production/veyra/$walk.json" \
    -out "$d/$walk" -sock "$d/$walk.sock" \
    -env ARCANE_EXPEDITION="$start" -env ARCANE_NO_AUDIO=1 -- "$d/game"
done
r="$d/capture"
python3 tools/play/orchard.py "$d/veyra.html" --start city-n07 \
  --desk-cover "$r/market.png" \
  --desk-shot Garden "$r/garden.png" --desk-shot "Tea lift" "$d/ride/fresh-cup.png" \
  --desk-shot "Lift market" "$r/market.png" --desk-shot "Load the cart" "$r/lock.png" \
  --desk-shot "Kite post" "$d/climb/post.png" --desk-shot "Water mill" "$r/mill.png"
printf 'Playtest and captures in %s\n' "$d"
```

The controller trip begins and ends in Central Station. The four
keyboard trips start in Veyra. They take both hunting trails, walk
the upper paths and ride the tea lift twice. The last trip crosses
Behind Falls, visits Seedfall and returns to help Edda. The captures
run silently. Listen for the lock in the live game.

The command above gives six stills. On the [private desk](../../../production/art-previews.md)
four views also show motion. Each clip samples the game every three
ticks. See the cart from confirmation, the tray from boarding, the kite
from the high walk and the mill from the spray. Save the game and open
it locally to play. The approved `veyra-game.1` starts in the market.
The shared `world-game` download starts at Central Station. Press **H**
and choose **Veyra** to start in the market from either file.
