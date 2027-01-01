# Keelward

[Playtest brief](../../../production/keelward/brief.md#first-playable-street) ·
[Approved camera](../../targets/keelward-v1.png) ·
[Scene](scene.json) · [Room](../../../../data/world/city-n03.room.json)

Start with `make world START=city-n03`. The middle view at camera x1280
is the meeting place. The outer views belong to the people who live
here. Give the player time to see the basket come down on the west side
and find the next ship taking shape on the east.

## What lines up

The scene and game share one layout. Keep the 640 × 360 camera stops in
step with the room. The fjord scrolls at 20%, the terraces at 45% and
the drifting ice at 60%. The quay, steamer and both piers move together
with the player's feet. The arches follow the four exits assigned by
the world map. Only the eight brass-edged walkways are jump targets.

The HUD takes the bottom 54 rows. Raise the walking edge from about
y274 in the painting to y256 in play. This leaves 50 rows for the
spillways and the water. In a group study, four 48 px Travellers at
screen x204, 257, 313 and 370 stood with their soles on y255. At the
lowest cradle block, 31 rows of sky and water separate a head on y208
from the chain block ending on y176.

Use the native [ship](../../studies/keelward-steamer/) and
[cradle](../../studies/keelward-hoist/) over the
[fjord](../../studies/keelward-fjord/). The working quay shares the
hull, cradle, derrick, floes and walkway tops with Shipyard Shelves.
The courier, queue, workshop pair, porter and mechanic use the existing
Caelbridge cast. The painting stays in the studio.

## What moves

The field updates at 60 Hz. The [captain](../../studies/keelward-captain/)
and [regulator](../../studies/keelward-regulator/) loop over their idle
poses until the player gives the signal. Their last 20 poses then play
once together, starting on the tick of confirmation. The sound and
raised hand meet at tick 48. The standalone layer viewer plays the
whole strips independently. Check the interaction in the game.

The [basket](../../studies/keelward-basket/) and
[child](../../studies/keelward-mitten/) share an eight-second loop.
Leave both offsets at zero. The basket stops on frame 40, the hand
goes up and comes down, then the lift starts back on frame 57.
Frames count from zero.

## Replay the walks

Run from the worktree root on Linux. Keep captures and the downloadable
game outside version control.

```sh
d="$(mktemp -d)"
(cd factory/capture && go build -o "$d/host" .)
go build -tags ebitenginevmguest -o "$d/game" ./cmd/game
xvfb-run -a "$d/host" -scenario docs/production/keelward/roundtrip.json \
  -out "$d/roundtrip" -sock "$d/roundtrip.sock" \
  -env ARCANE_EXPEDITION= -env ARCANE_NO_AUDIO=1 -- "$d/game"
for walk in capture climb shelves; do
  start=city-n03
  if [ "$walk" = shelves ]; then start=shipyard-shelves; fi
  xvfb-run -a "$d/host" -scenario "docs/production/keelward/$walk.json" \
    -out "$d/$walk" -sock "$d/$walk.sock" \
    -env ARCANE_EXPEDITION="world/$start" -env ARCANE_NO_AUDIO=1 -- "$d/game"
done
r="$d/capture"
python3 tools/play/orchard.py "$d/world.html" --start world \
  --desk-cover "$r/dock.png" \
  --desk-shot Bakehouse "$r/bakehouse.png" --desk-shot Workshop "$r/home-road.png" \
  --desk-shot "Dry dock" "$r/dock.png" --desk-shot Training "$d/climb/beam.png" \
  --desk-shot Shipyard "$r/shipyard.png" --desk-shot "Iven’s signal" "$r/signal.png"
printf 'Playtest and captures in %s\n' "$d"
```

The controller walk starts in Central Station, follows the trade road,
gives the signal and returns to the station. Two keyboard walks start
under the ship. One covers all five street views and the round trip to
Shipyard Shelves. The other takes the upper paths and waits for the child.
The final walk starts at Shipyard Shelves, visits The Last Keel and
returns through the shelves to Keelward. Listen in the live game.
The scripted captures run silently.

Use `world-game` on the [private review desk](../../../production/art-previews.md)
for the connected build. The saved file starts at Central Station.
Press **H** and select **Keelward** for a fresh run on the quay.
