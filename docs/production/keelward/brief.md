# Keelward · The suspended dry dock

**Concept 01 · [Approved visual reference](../../art/targets/keelward-v1.png) · 1 January 2027.** N03 · Glacial inlets. Use the existing
`city-n03` area in the [settlement study](../settlements/brief.md).
Keep the scale and walking pace of the [first playable street](#first-playable-street).
Keelward remains a working name.

## How it should feel

**Quiet trust** · *I duck. Nobody else does.*

Let the keel feel heavy and the people beneath it
completely at ease. You should be able to pick out who has the last word.
If the street looks like an accident about to happen, try again.

[Life in Keelward](../settlements/city-feel.md#keelward) · Direction for the second review.

## Around the corner

A basket of hot pies comes down from a bakehouse on the shelf above. The
smallest child in the queue holds up a mitten. Even the tallest shipwright
waits for the little hand to come down before reaching in.

## Arrival and return

A ship hangs over the street. The guard has time to fold his arms. A few steps away, someone is still talking outside the workshop.

Walk in from Caelbridge past the warm workshop. Cross the open gap under the keel to the Bridge Company guard, then turn back and find the lever against the fjord. Keep the roads to Cinder Cove and Bellwater, plus the separate path to [Shipyard Shelves](../shipyard-shelves/brief.md). The open upper valleys stay wild.

At 30 a Vanguard braces the practice beam. At 70 the crew could wait for your signal to lower an entire ship.

## Audio

Cliff echoes give way to low brass as the ship fills the view. Step from hard slate onto hollow timber. When the guard signals, silence the winches. Let the timber strain until a single deep catch takes the weight. On departure bring the open water forward again. On a busy tenth visit keep the guard audible above the winches.

## Review

Open `city-keelward.1` in the [eight-city review](../settlements/cities.md). Keep the original in this pass.
[Creative review](../settlements/city-review.md) · 1 January 2027

The guard has folded his arms. People outside the workshop carry on talking. Their calm makes that huge weight overhead feel safe enough to walk under.

The lever reads clearly against the water. In a production pass, align the walking edge with the Traveller’s boots and check the clearance under the cradle with a group.

**Would you stop underneath the ship to talk to a friend?**

[Generation notes](../settlements/city-prompts.md) · PNG SHA-256
`4050a0a53b0292a44f9642d6441452d7ecacaa1748a594ce816cb758a17a5e1d`

## First playable street

**Owner review · 1 January 2027.** The five-screen quay felt good in
`keelward-game.1`. Keep the long walk between the outer gates and the
short walk from either trade road to the gathering place under the ship.

Run `make world START=city-n03` to stand under the ship.
For the approach on foot, start on `road-n03-n02` and
take the exit marked Keelward. Both starts use the [connected world](../world-map/playable.md).

On the [private review desk](../art-previews.md), open Keelward on the
world map. Choose **Game playtest** and open the downloaded file locally.
Press **H** and select **Keelward** to begin at the dry dock. The original
six views and the approved playtest remain available as `keelward-game.1`.

For the full trip, press **H** and start a fresh run in **Connected
world**. Leave Central Station through the sunlit arch. Tap **Up** at
the plaza fountain, take the second gate from the left in Caelbridge
and follow the road west. The gate junction and road are still grey.
The first sight of Keelward is the forge and the ship’s bow.

The continuous 3,200 px street spans five views at 640 × 360. Walking
from the western gate to the eastern gate takes about 20 seconds at
150 px/s. The trade roads come in near the middle so a regular visitor
can meet friends in three seconds. The entire ground route is safe.
Every climb is optional.

| From west to east | What to look for |
| --- | --- |
| Bakehouse | Climb to the hot pies or wait in the queue below. Watch the little mitten when the basket stops. |
| Company workshop | The Caelbridge road opens beside a working forge. Two people carry on talking as the ship fills the view. |
| Suspended dry dock | Stand in the open space under the keel. Walk right to Captain Iven. |
| Training yard | Pass the Water Clocks road. Climb the three decks above the practice beam for a view into the shipyard. |
| Shipyard | A mechanic works beside a ship still on its cradle. The last arch leads out to Shipyard Shelves. |

Press **J** or **X** near Iven. Choose **Give signal** with **Enter**
or **A**. Iven raises his hand and the red handle answers it. Choose
**Just watch** to leave the crew at rest. Walk on at any time during
the two-second test. The ship stays up. The trial is repeatable and has
no effect on jobs, quests or rewards.

The first job stays in Caelbridge. A player learning Vanguard later
would visit Iven here. The practice beam at 30 and the full ship lift
at 70 belong to this same home. The 120 visit belongs on the frontier.
Those lessons and building interiors remain future work.

### Returning on foot

The [street test](../../../internal/expedition/keelward_test.go) takes
each exit, walks back in and times the trip to the centre at x1600.
Times start as soon as the player can move and stop within two pixels.

| Road or trail | Gate x | Arrival x | Walk to the keel |
| --- | ---: | ---: | ---: |
| Fish curing · `road-03-n03` | 96 | 144 | 582 ticks · 9.70 s |
| Caelbridge · `road-n03-n02` | 1098 | 1146 | 181 ticks · 3.02 s |
| Water clocks · `road-n03-09` | 2101 | 2053 | 181 ticks · 3.02 s |
| Shipyard Shelves · `shipyard-shelves` | 3104 | 3056 | 582 ticks · 9.70 s |

The neighbouring towns still carry their working map labels. Learn
the name of the eastern hunting trail by taking it once. All four
arches use **Up**. The arches lead to other locations. The buildings
on the quay provide the outdoor setting.

Open the Map tab and choose **Local**. The [eleven map points](../../../data/world/city-n03.notes.json)
include the four exits and seven stops on the quay. The map opens near
the player. From the meeting place, one step right selects Iven.
Arriving from Caelbridge, he is within speaking range in under four
seconds if you walk straight past the workshop.

### Listening check

The playable pass reuses firm foot contacts on the quay and brass on
the elevated ironwork. Jump between the materials in both directions.
The lever's single brass sound lands with the hand at 0.8 seconds and
uses the game’s sound effects setting.

The [audio direction](#audio) still calls for music, harbour ambience
and a deeper catch. On the way in, let the brass enter as the hull
comes into view past the forge. Fade back to open water towards either
outer arch. Keep the basket creak local to the bakehouse and the mallets
at the shipyard. Leave the space under the keel quiet enough to hear
Iven on a tenth visit. Compare a walk straight through with one that
stops for the signal.

[Room geometry](../../../data/world/city-n03.room.json) ·
[Scene and capture instructions](../../art/scenes/city-n03/README.md) ·
[Controller trip from Central Station](roundtrip.json) ·
[Street and eastern gate](capture.json) · [The Last Keel and back](shelves.json)

Private game review `keelward-game.1` · base `1ac24e9` · HTML SHA-256
`e1a6f334af2cba3380f0f7a715e26e3504fedf17308e338df3b30dc670972e39`
