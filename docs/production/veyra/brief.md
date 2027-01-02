# Veyra · The lift market

**Concept 03 · [Approved visual reference](../../art/targets/veyra-v3.png) · 1 January 2027.** N07 · Suspended uplands. Use the existing
`city-n07` area in the [settlement study](../settlements/brief.md).
Veyra is the working name for the city above the falls.

## How it should feel

**The thrill of keeping up** · *I thought we’d have to stop. We didn’t even slow down.*

Catch a wheel crossing a real join while another load
is already moving. Show the height below the street and a clear way to
join the flow. A machine on display in an empty square misses the rush.

[Life in Veyra](../settlements/city-feel.md#veyra) · Direction for the second review.

## Around the corner

The tea stalls have serving hatches on two floors. Pass a chipped cup in at
the bottom, ride up with the freight, and a fresh one is waiting at the top.

## Arrival and return

A porter starts rolling his cart before the lift has stopped. A Machinist eases the last crate into place just as the wheels reach the seam.

Approach along the lower market from Dewbank. Cross to the deck and look back at the stepped awnings. Preserve routes to Bellwater, Thawbell, Kitesend, Pearlwick and Duskmere and the [Floating Stones](../floating-stones/brief.md) trail. Keep the street usable when the lift is elsewhere.

At 30, catch a crate. At 70, try balancing a whole convoy while the market keeps trading.

## Audio

A sparse electronic pulse rises out of the waterfall wash. Let stone steps ring on brass. Fit the deck lock between the rattles of the cart’s front and back wheels. The chatter never breaks. On descent the falls swell, then break into individual drops towards Dewbank. Keep the lock clear of cart wheels and skip the flourish on repeated loads.

## Review

Open `city-veyra.3` in the [eight-city review](../settlements/cities.md). Compare it with `city-veyra.1`.
[Creative review](../settlements/city-review.md) · 1 January 2027

One wheel has cleared the join. The other is still on brass. Beyond the running couriers, whole streets climb the falls. Try to take it all in without missing your ride.

Keep the join clear at the Traveller’s actual height. Test a cart passing a group at the same time as a crate rises. The fixed route must stay open when the lift is elsewhere.

**Can you feel the rush of crossing without breaking stride?**

[Generation notes](../settlements/city-prompts-02.md) · PNG SHA-256
`326e7e91f4f6554e3ad0267f15ab87b51898619ae5bc27fa0da176233f603733`

## Listening to the first playable street

**Proposal.** Keep the first pass to [existing game sounds](../../audio/playback.md).
From either trade road, let the first boot on stone announce the market.
Across all five screens, keep the same stride. Use the firm ground takes
on stone and the brass layer on the freight deck and metal walks. Jump
from one to the other in both directions. The push uses the surface just
left and the landing uses the new one.

Press **J** or **X** near Edda Wren and keep walking. Let the claw level
the crate quietly. The apple cart rolls left at 75 px/s. Listen for each
wheel leaving brass for stone at x1664.

| Contact | Tick from confirmation | Gain before the effects slider |
| --- | ---: | ---: |
| Front wheel reaches the join | 48 · 0.80 s | 0.32 |
| Lock seats as the deck levels | 72 · 1.20 s | 0.74 |
| Rear wheel clears the join | 96 · 1.60 s | 0.26 |

Rotate the six 125 ms `pipeSound` takes on the
[same voice as Keelward’s catch](../../../cmd/game/field_events.go).
Pan each knock from the Traveller towards the join. The 400 ms between
contacts gives each ring time to clear. Keep boots centred so even a
landing on the lock tick can sound alongside it.

Leave the tea hatches and passing couriers quiet. The [regional music](../../audio/music-guide.md#regional-soundtracks),
falls and chatter in the [concept](#audio) await their own recordings.
Clear the market sounds on every road or trail out. Returning starts
with fresh footsteps and a quiet deck until Edda helps with another load.

On the tenth visit, try running straight through, then help while jumping
across the join. On small speakers with the picture hidden, can you hear
the change of surface and pick out the lock between the wheels? Pause
mid-crossing and resume. Each contact should sound once, even with the
button held. With effects muted, check the crossing still reads by eye.

## First playable street

**Owner approval · 2 January 2027.** The owner approved `veyra-game.1`
for the [connected game](../world-map/playable.md). Keep the street open
while the cart crosses. Both the freight deck and the tea lift can move
at once. The Machinist lessons and regional soundtrack remain separate.

Start in [Veyra](../../../data/world/city-n07.room.json)
with `make world START=city-n07`. Five 640 × 360 views share a continuous
street at y256. Look down through the supports. The road stays open
while the cargo moves. Walk from the west rim to the eastern spray in
about twenty seconds. Both upper walks are optional.

| From west to east | What to look for |
| --- | --- |
| Hanging garden | Follow the drifting stones back to the high grass. |
| Tea market | Press **Up** at the lower hatch to ride with the cups. Take the upper walk back across the awnings. |
| Lift market | Meet Edda Wren. Watch the couriers race across the falls as a cart rolls onto stone. |
| Kite post | Climb over the luggage shelf. Follow the line from the spool to a letter with a red wax seal. |
| Mill | Follow the turning wheel to the trail behind the falls. |

Walk left from the meeting place. Press **J** or **X** near Edda, then
choose **Load the cart** with **Enter** or **A**. Watch her guide the
apples down between the baskets. Start walking as soon as she gives
the signal. The other choice, **Just watch**, leaves the cart waiting.
There is no reward or contract. The next porter is ready in 6.4 seconds.

The first job stays in Caelbridge. Travellers returning to learn
Machinist would meet Edda here. The crate at 30 and the convoy at 70
belong to Veyra. The 120 lesson belongs on the frontier. The practice
run leaves those lessons and the player's job untouched.

To try the existing [Machinist kit](../../../README.md#try-the-machinist)
while a delivery is in progress, open **Character** with **Tab** and
press **C**. Use **Tab** and **Esc** to leave the trial. Close the
character page with **Esc** to pick up the crossing where you left it.

### Placing the doors

Keep all eight links on the [existing chart](../../../data/world/routes.json).
Give the lower market and the kite road the nearest doors to the join.
Each arrival sets the Traveller down 48 px towards the meeting place.
The [local map](../../../data/world/city-n07.notes.json) shows the street
and its seven landmarks. Neighbouring towns retain their working labels.

The [street test](../../../internal/expedition/veyra_test.go) takes
each arch in both directions. The return walk ends within two pixels
of the meeting place at x1600. Times start on the first playable tick.

| Road or trail | Gate x | Arrival x | Walk to the market |
| --- | ---: | ---: | ---: |
| Floating Stones · `floating-stones` | 96 | 144 | 582 ticks · 9.70 s |
| Water clocks · `road-09-n07` | 448 | 496 | 441 ticks · 7.35 s |
| Thaw pastures · `road-n07-05` | 784 | 832 | 307 ticks · 5.12 s |
| Nurseries · `road-10-n07` | 1136 | 1184 | 166 ticks · 2.77 s |
| Kite school · `road-n07-08` | 2064 | 2016 | 166 ticks · 2.77 s |
| Shell buttons · `road-n07-12` | 2416 | 2368 | 307 ticks · 5.12 s |
| Moth watching · `road-n07-11` | 2752 | 2704 | 441 ticks · 7.35 s |
| Behind Falls · `fall-curtain` | 3104 | 3056 | 582 ticks · 9.70 s |

Use **Up** under a coloured dome. Jade marks the two outer trails.
Take each trail once to learn its name. The six red and blue arches
lead to trade roads. The stalls are open to the street.

### Try the two lifts

Start at Central Station, take the plaza fountain to the gates and
come through the Nurseries. Walk right until Edda looks round. Check
that her hand and the lock agree when the crate lands. Step onto the
brass as the cart rolls the other way.

Try a second load and immediately run left. Pass the Nurseries and
press **Up** once at the chipped cup. The two lifts can work together.
Wait at the upper hatch for fresh tea and watch the tray leave without
you. Jump to the next balcony or walk back down. Next time, try jumping
off halfway. The street stays open on both sides.

Open the Map tab and choose **Local**. From the meeting place, one
step left selects Edda. One step right shows the wheel of the freight
lift. Check both directions after riding the tray.

For a longer return trip, take the jade arch beyond the mill. Cross
Behind Falls to its far exit and step through to [Seedfall](../world-map/hunts-7.md#play-in-the-game).
Come back the same way. The arch by the mill should now name the trail.

[Scene and capture instructions](../../art/scenes/city-n07/README.md) ·
[Controller trip from Central Station](roundtrip.json) ·
[Street and hunting trails](capture.json) · [Both upper walks](climb.json) ·
[Tea service](ride.json) · [Seedfall and home](seedfall.json)

### Play from the world map

Open Veyra at `/#world/city-n07` on the [review desk](../art-previews.md).
Choose **Game playtest** and open the downloaded file locally. It starts
at Central Station. Press **H** and select **Veyra** to start a fresh run
in the market.

### Approved playtest · 2 January 2027

Open `veyra-game.1` on the [review desk](../art-previews.md). Choose a
view marked **▶** to watch the crossing or the tea service. Download
the HTML and open it in a desktop browser to walk the street offline.
Press **H** for the other places you can visit.

Private game review `veyra-game.1` · source `5efbd68` on `a3ce123` · HTML SHA-256
`a3b04339ffb9e3eb522c1227148ef36aca867054477137d541b07e23ffc83d39`
