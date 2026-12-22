# The Koi crossing · playable study

[Terminal](scene.json) · [Cabin](../expedition-cabin/scene.json) ·
[Landing](../expedition-landing/scene.json) ·
[Approved views](../../../production/caelbridge-expedition/brief.md#koi-crossing--fourth-review) ·
[Playtest](../../../production/caelbridge-expedition/playtest.md)

Run `make ferry` for the playable trip. The two berths share the same
hull. Both show the six people aboard through the windows. The terminal
usher, cabin purser and pier steward each have their own artist and sprite.
See the [cast and dialogue review](../../../production/caelbridge-expedition/cast-review-v2.md). The game places the
traveller, direction markers and HUD separately. The HUD covers rows
306–359. All drawings are editable Pixelaite studies with local tints.
The playable composition is ready for review.

## From the clock to the boarding plate

Walk past the clock, then follow the two lobes of the tail to the brass
collar. The long fin in front of the windows is a separate side fin.
The city uses the left end of the crossing panorama at (0,−54), with
25% scroll. The quay and 960 × 306 hull both sit at (0,0) and move at
100% with the playfield. The usher stands at (672,288).
The canopy sign sits clear of the ticket clock. The boarding indicator
sits inside the arch, with a bright catch that closes when in reach.

| Camera X | What to check |
| --- | --- |
| 0 | Both tips at x76, clear of the ticket clock at (64,208). |
| 160 | The saloon windows, silhouettes and side fin lead to the hall. |
| 256 | Boarding plate at screen x320 and gold eye at x624. |
| 320 | The prow fits in frame. Walk left to return to the plate. |

The full hull spans x76–947. The 96 px brass threshold is centred at
x576. Its middle 32 px light up for boarding. The surrounding walkway
remains continuous at y288.

## Motion at the quay

Each frame lasts 100 ms. Lake ripples at (0,158) follow the city at 25%
scroll over 3.2 seconds. Behind the stationary hull, the fork at (64,88)
moves over 4.8 seconds. Its root stays fixed in the collar. The gold
aperture at hull offset (856,152) narrows and catches the light on a
six-second cycle at both berths. At the landing the fork is offscreen.

At the ticket window the cashier checks and offers a ticket every six
seconds. The singer and porter share a 7.2-second cycle. Watch for the
porter’s nod while the boarding pass is raised, then the pack shifting.
The usher’s six-second strip shows her invitation and bow. In play she
gestures as the Traveller approaches the arch.

## Watch the windows

The cabin has a fixed 640 px camera. The landscape alone traverses
640 px in 600 active ticks after a 180-tick countdown. The voyage clock
runs from zero to 780 and holds there. The closed door changes to an
open gangway at tick 780, matching the first available exit prompt.
The reverse trip samples the same landscape from right to left.

In the offline scene preview the camera slider controls the panorama,
and the time slider controls the door. Compare X0 at 0 s, X320 at 8 s
and X640 at 13 s. Swap the endpoints for the return. The preview
loops the door after 26 s. In the game the door stays open until exit.

Check the seller and luggage rack near x112, chime above x320, pair
on the bench near x400, purser at x515, pipe entering the deck at x544
and telescope near x592. The clear middle panes let the player watch
the clock tower disappear. The deck stays level at y272.

## Life in the saloon

Both berths show the same six passenger animations at 40% scale. Each
pair shares a clock with no offset. In the preview, watch the seller dip
at 1.3 s and the buyer bow at 2.8 s. The cup stays between their hands
throughout the 7.2-second loop. On the bench the student leans in as the
page rises at 2.9 s, then nods at 4.6 s. The lesson repeats every 8 s.

Steam curls above the samovar at (91,171) every 4 s. Window light sweeps
across the swinging chime’s glass fins and catches the observer’s wrist
at the telescope. Both loops last 4.8 s. The purser raises
his watch into the light every 6 s. These motions continue after docking.

## Glasswater Landing

The same ship at (−448,−32) places the eye at (432,144) and the threshold
at (128,256). The willow sits behind the prow so the gold eye stays clear.
The water and violet current reuse the hunting grounds' two-second loops.
The traveller steps onto the pier at x176, beside the steward at x208.
The reed sign and path to Reedbank are at x592. Try the west door for the return trip.

For owner review, can you spot the open hall from the clock, then find
the left exit aboard after looking through the windows?
