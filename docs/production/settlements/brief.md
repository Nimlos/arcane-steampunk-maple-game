# Towns, cities and the five job families

[Open the settlement map](../world-map/settlements.html#all) · 31 December 2026

**Decided on 31 December 2026.** Choose the first permanent job in
Caelbridge at **10**. Advance in the [same family home](#where-a-job-takes-you)
at **30 and 70**. At **120**, advance in the frontier. The owner approved
the five family destinations. Exact frontier sites, trials and travel
arrangements remain open. Keep the [mentor trials and permanent choices](../../studio-direction.md#characters-and-jobs).

**Placement proposal.** Keep all 24 pins from the [connected build](../world-map/playable.md).
Only Caelbridge has a fixed name and location. The game uses the working
names [Keelward](../keelward/brief.md) at `city-n03` and
[Veyra](../veyra/brief.md) at `city-n07`.
The other five cities and sixteen towns still have grey rooms. The names
below are candidates for discussion. Use the existing room IDs in production.
The map draws the [regional loops](../world-map/journeys.md) between settlements.
It omits local trails, the opening koi crossing and the separate Reef ferry.

**Review record.** The owner accepted the five destinations in
`settlement-jobs.2` from `c0d379b` and specified the level 70 return and
level 120 frontier advancement. The fifteen branch trials remain ideas.
The [standalone study](../world-map/README.md#towns-cities-and-job-families)
uses the original 1536 × 1024 drawing with coordinates from the top left.

| Private map | Scope | HTML SHA-256 |
| --- | --- | --- |
| `settlement-jobs.2` | Approved family destinations | `f8d3e9e51e28c3ef3d6f9951ca56a7c6b1a3f622c9525ebbd8c9b539133935e6` |
| `settlement-jobs.3` | Reference with advancement levels | `bd2f133b05afa625abe401f38c593b05ce38fe8f7ac1746ad9640c0ba2a67743` |

## How big should a town be?

**Playtest proposal.** Count the widths of a 640 px view along the main
street. At [150 px per second](../level-layout/README.md) a screen takes
about 4.3 seconds to walk. The times below assume a straight walk without
stops. Count optional interiors and side streets separately.

| Place | Main street | Approximate walk | What earns the distance |
| --- | --- | --- | --- |
| Small town | 2–3 screens · 1,280–1,920 px | 9–13 s | A meeting place and a view of the local trade between the roads |
| Smaller job home such as Kitesend or Duskmere | 3–4 screens · 1,920–2,560 px | 13–17 s | The teacher at work and a place to try the family's craft |
| Major city | 5–8 screens · 3,200–5,120 px | 21–34 s | Distinct neighbourhoods around a shared landmark, with extra rooms where useful |

Put a familiar entrance within about one screen of the meeting place and
teacher. A level 70 return should be quick even if the first visit lasted
an hour. Let a player who came to explore climb above the shops or keep
walking until the working city gives way to the hunting trail.

**Owner review · 1 January 2027.** [Keelward’s five-screen quay](../keelward/brief.md#first-playable-street)
felt good in play. Use it as a reference for major cities. It takes about
20 seconds to walk between the outer gates and just three seconds to
reach the gathering place from either trade road. The other sizes remain
proposals. The existing rooms in Caelbridge keep their individual sizes.

**Owner approval · 2 January 2027.** [Veyra’s lift market](../veyra/brief.md#first-playable-street)
fits six trade roads and two hunting trails on a five-screen street.
From the Nurseries or Kite School road, a returning Traveller reaches
the centre in under three seconds. The outer trails start beyond the
hanging garden and the mill.

## Sixteen towns

The number in each row is the suffix of its game ID, for example `town-08`.
Select the name to see the pin, coordinates and neighbours.

| Town | Where it sits | Where friends meet |
| --- | --- | --- |
| [01 Greenveil](../world-map/settlements.html#01) | N01 Barrier islands, sheltered side of the western ridge | Under the kelp frame that lifts a green curtain across the harbour |
| [02 Reedwick](../world-map/settlements.html#02) | N02 Reed delta, dry bend south of Caelbridge | On a weaving porch made by rolling up the walls of several homes |
| [03 Cinder Cove](../world-map/settlements.html#03) | N03 Glacial inlets, small cove west of the shipyards | At the common flue warming the fish racks |
| [04 Bluevault](../world-map/settlements.html#04) | N04 Ice basins, gravel lip of the high western lake | In blue daylight under the straw roof of the ice store |
| [05 Thawbell](../world-map/settlements.html#05) | N04 Ice basins, green saddle below the eastern lake | By the painted gates that sort the returning herds |
| [06 Galecrest](../world-map/settlements.html#06) | N05 Storm headlands, river bend below the northeast ridge | Under the counterweights of a great brass bird that folds its wings before a gale |
| [07 Redclay](../world-map/settlements.html#07) | N06 Ochre canyons, flat rim of the eastern cut | In the rain jar court, looking for the first dark patch beneath a leaking pot |
| [08 Kitesend](../world-map/settlements.html#08) | N07 Suspended uplands, eastern bluff above the updraft | At the school reel where a giant steering fin casts its shadow |
| [09 Bellwater](../world-map/settlements.html#09) | N08 Waterfall forest, slow river above the drop | Beneath the tipping bowl that marks noon for the clockmakers |
| [10 Dewbank](../world-map/settlements.html#10) | N08 Waterfall forest, spray fan below the cliffs | At the silent bench behind the rock in the moss nurseries |
| [11 Duskmere](../world-map/settlements.html#11) | N09 Violet foothills, meadow below the grove | Behind the shutters where families count moth shadows on pale boards |
| [12 Pearlwick](../world-map/settlements.html#12) | N10 Inland sea, above the old waterlines northwest of the exchange | At the polishing wheel where empty shells become buttons |
| [13 Foldwing](../world-map/settlements.html#13) | N11 Fog peninsulas, sunny hollow inland of the ridge | Below the lowest drying perch as the first gliders spread their wings |
| [14 Grafton Bend](../world-map/settlements.html#14) | N12 Southern riverwoods, slow bend northeast of the market | Under the grafting awning where saplings drift past on rafts |
| [15 Longtwist](../world-map/settlements.html#15) | N13 Windward cape, sheltered valley west of the sailmakers | At the wheel drawing three strands of silver grass into rope |
| [16 Fernspring](../world-map/settlements.html#16) | N14 Basalt shore, older lava flow above the coast | At the warm foot pools behind the first line of ferns |

## Eight cities

Start with [what it feels like to arrive](city-feel.md). Compare the
[eight city paintings](cities.md) at street level, including the proposed
interior of Caelbridge’s Commission Hall.

The city codes refer to their regions. Use `caelbridge` for the opening city
and the lowercase code after `city-` elsewhere, for example `city-n03`.

| City | Where it sits | What brings people together |
| --- | --- | --- |
| [N02 Caelbridge](../world-map/settlements.html#N02) | Reed delta, wooded northwest headland of the sheltered inlet | Meet at the fountain in Founders’ Plaza before choosing a first job |
| [N03 Keelward](../world-map/settlements.html#N03) | Glacial inlets, stone shelf above a deep cove | Tiered dry docks where ships hang above the street through winter |
| [N06 Ochrewell](../world-map/settlements.html#N06) | Ochre canyons, bend beneath the cliff reservoirs | The public pump test sends a jet towards the highest cistern |
| [N07 Veyra](../world-map/settlements.html#N07) | Suspended uplands, broad bank above the falls | A freight deck rises to become part of the market floor |
| [N10 Merecross](../world-map/settlements.html#N10) | Inland sea, low southern peninsula | The weighhouse stands still while the stalls follow the lake |
| [N11 Lumaire](../world-map/settlements.html#N11) | Fog peninsulas, point inside the eastern bay | A chain of pilot mirrors announces ships before families can see the sails |
| [N12 Sovelle](../world-map/settlements.html#N12) | Southern riverwoods, high meadow inside the bend | Crews sort buoyant fruit in a market with floating streets |
| [N13 Vesper Cape](../world-map/settlements.html#N13) | Windward cape, grassy saddle between two streams | A sail test reveals a valley of roofs when the canvas folds away |

Keep the [approved opening views](../../art/targets/README.md#caelbridge).
Caelbridge still has a grey city gate. Both ends of the Grand Aetherbridge
stay inside the city. Glasswater Landing stays wild. Keep both crossings
between 09 and 10. Leave Aetherfall unplaced and N15 free of settlements.

## Where a job takes you

**Recommendation.** Let players recognise their future teachers at work.
In Caelbridge, a mentor can point out a patched sail on a departing load.
On the cape the same stitch identifies the line whose shadow needs cutting.
A friend in another family can watch the sail fill and still use the yard
as a meeting place. All towns remain safe and open to everyone.

**Approved homes for 30 and 70.** The destinations in the table apply
to every branch in the family. The routes and demonstrations are examples.
All five [regional hunting ranges](../world-map/levels.md#ordinary-hunts-and-risky-crossings)
include 30. Only the suspended uplands include 70 among these regions.
Training takes place in town regardless of the nearby hunting range.

Use *The Adventurer’s Codex*, revision `adventurers-codex.4`, for the
institutions and branch ideas. Its Caelbridge and Glasswater stories can
introduce the mentors. Give their pupils a chance to work alongside them
away from the city. Keep the original stories intact. Individual
branch mechanics and the staging of each trial remain open.

| Family and institution | Example trip from Caelbridge | Nearby levels | What the mentor demonstrates |
| --- | --- | --- | --- |
| Vanguard · Bridge Company | Northwest to Keelward | 16–32 | Captain Iven drains the lift from a beam to brace a ship cradle. The guard leaves last. |
| Machinist · Brassworks Mutual | Dewbank → Veyra | 22–72 | Edda Wren catches a crate in floating claw plates. Its weight levels the lift and a porter rolls a cart across. |
| Marksman · Route Office | Dewbank → Veyra → Kitesend | 22–72 | Kes shoots a line through a sail and grows the arrowhead beyond a moving ring, leaving the cloth whole. |
| Aethermancer · College of Wild Forms | Reedwick → Duskmere | 10–42 | Melia guides one rising bead under a shutter and hatches a glass koi on the far side without disturbing the moth count. |
| Shadowblade · Last Post | Reedwick → Vesper Cape | 12–30 | Ves Iri hooks the shadow of a jammed knot as it sweeps across the yard. One cut through the shadow frees the sail. |

### Three paths in each place

Let one landmark serve all three trials. A player can try the alternatives
in the same visit and see another pupil taking a different approach.

| Place | First demonstration | Second demonstration | Third demonstration |
| --- | --- | --- | --- |
| Keelward | **Bellbreaker** drops a floating dock bell to stop a trolley. | **Sky Lancer** hangs a lance over the rigging to catch a passing kite. | **Ruinbinder** borrows slipway stones to shelter a surveyor. |
| Veyra | **Silkwright** steers a brass dragonfly between lifts to stitch the market awning. | **Furnace Walker** flows under a wheel and casts iron arms to brace it. | **Koi Pilot** spends lift from the fins to shoot a low buoy. |
| Kitesend | **Prism Archer** splits sunlight across three shutters. | **Lodestone Gunner** separates barrels to ring two wind plates. | **Fuse Archer** lights lanterns without scorching the kites. |
| Duskmere | **Stormcaller** hatches a squall between vanes. | **Chronomancer** calls back the second a moth saw a counting board break. | **Star Shepherd** draws a swan above the dark grove to ring three bells. |
| Vesper Cape | **Houndmaster of Dusk** sends a shadow beneath a fallen sail to find a courier. | **Horizon Thief** reaches through sunset to take a pennant behind the sail. | **Mask Thief** hangs a mask on canvas so a windup brute charges its own face. |

These are teaching moments. Keep the chance to try each branch's equipment
and signature skills with a mentor, inspect future choices and explicitly
confirm a permanent advancement. Keep promotion in the Meridian Commission
separate. No monster, local quest or party membership is required.

### Coming home at 70

**Proposal.** At 30 the mentor shows you how the work is done. At 70
the crew trusts you to lead it. In Keelward, the first lesson could take
place under a practice beam. On the return visit, the dockmaster hands
you the release lever for a whole ship. You give the signal and the crew
follows it. The same landmark shows how your standing has changed.

**Travel check.** The [family visits](../../design/progression.md#jobs-and-skill-levels)
are the exception to continuous forward travel. Compare a level 70
Machinist already hunting near Veyra with a Shadowblade returning to
Vesper Cape from the uplands. The cape road doubles back through Reedwick.
Time both the arrival and the trip back to the player's hunting party.
Test discovered transport separately from walking. Keep town services,
local hunting ranges and other progression independent of these visits.

### Out on the frontier at 120

Give every family a way to advance along either mainland journey.
For a first test, compare a mentor on the Ochre canyons approach to Storm
with one on the Inland sea approach to Fog. Both are [examples of territory
at 120](../world-map/levels.md#two-mainland-routes-and-an-optional-reef).
Check the optional southern journey from the Basalt shore separately.
Keep the Reef ferry optional and allow players to continue from the
frontier without returning home. The individual locations remain open.

## Audio

Keep [Plaza and Reedbank playback](../../audio/playback.md) intact. At 10,
Caelbridge sounds like home to all families. Later, let the music identify
the [region](../../audio/music-guide.md#regional-soundtracks) and the work
identify the teacher. Keep the music running through practice.

| Destination | Arrival and return | What confirms the action |
| --- | --- | --- |
| Keelward | Cliff echoes give way to low brass under the hull. Open water returns beyond the yard. | Timber groans under load. A deep catch sounds once when the cradle holds. |
| Veyra | Past the quiet leaf drops at Dewbank, the falls swell beneath a sparse electronic pulse. Descend into spray, then hear individual drops again. | The lock seats only when the deck is level. |
| Kitesend | Carry Veyra's pulse uphill, lighter beneath the wind. Hear the falls again on descent. | The reel clicks on release. The arrowhead opens with a metallic ping beyond the ring. The line pulls taut and stops the reel. |
| Duskmere | Carry a quiet pulse from the looms into the meadow. Withdraw it behind the shutters and restore it on the walk out. | A glassy tick marks the koi hatching beyond the shutter. The moths keep their rhythm. |
| Vesper Cape | Let the loom fade into ridge wind. Bring warm brass into the sheltered yard. Hear wind before the loom on return. | Leave a breath of silence as the shadow splits. The cord snaps and the intact sail fills with a low flap. |

Reuse firm ground, grass and brass. Test timber at the porch and cradle,
especially on jumps from stone. Give the player's result priority over
chatter and nearby practice. Reserve a separate visible confirmation for
permanent advancement. On the tenth crowded visit, mute music and identify
the destination and a successful attempt by ear. Mute all sound and check
that both still read.

## One place at a time

Start with Keelward to test protection as everyday work. Use a fresh
[area brief](../README.md#design-a-new-area) for each selected place.
Keep its existing [town](../world-map/town-sites.js) or
[city](../world-map/city-sites.js) record, [city sound study](../world-map/city-sites.md#audio)
and local exits together. Coordinate with neighbouring hunting grounds
through their existing IDs. Leave those grounds to their own briefs.

> $creative-director Explore only city-n03 in N03 using the settlements
> brief. Compare meeting beneath a suspended keel with meeting at the
> release lever above the dock. Check the approaches from Caelbridge,
> town-03, town-09 and Shipyard Shelves. Bring in $audio-director for
> the local route. Keep the Vanguard home here at 30 and 70.
> Show how the crew recognises a returning adventurer. Keep the name
> provisional and preserve all exits and the open valley.
