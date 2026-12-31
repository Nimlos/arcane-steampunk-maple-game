# Caelbridge · Glasswater expedition

Play the full trip with `make game`. On a Mac with the
[launcher](../../../setup/linux-desktop.md#play-the-latest-main-on-the-laptop),
run `arcane_play`. The three optional jobs lead from a cut strap to
corrupted bellfruit and the water that feeds the orchard.
Use `make landing` for the second offer or `make current` for the third.
The [final review](final-review.md) records the verified routes and open risks.
See the [gameplay handoff](README.md) for the current implementation and tests.

See [the Traveller cast pass](cast-review-v3.md) for the current character review
and [the previous pass](cast-review-v2.md) for the ferry signs and dialogue.
The brass Up signs turn ivory and gold when an exit is in reach.
The arrow over the cabin door appears once the ship docks.

## Borrow the Machinist kit

On the Character overview press **C** or the left trigger. The traveller
stays paused while you play the [Reedbank trial](../../../spikes/snap-shut/README.md)
with all six skills. **Tab** or **Back** shows the controls and tally.
From there press **Esc** or the right face button to return. Your original
position, quests, resources, equipment and level 1 skill choice stay intact.
Reopening the trial starts a fresh hunt. `make machinist` goes there directly.

## Read the live HUD

The illustrated console appears as soon as you start `make game`. Press V
to compare the blockout and its text strip. Press V again to come back.

- **Travel.** On the minimap, gold marks you and cyan marks exits. Walk
  past the station arch and watch the compass arrow turn back. Step onto
  the plate for a gold **Up** prompt. On the ferry, watch the countdown
  and crossing bar. The cabin exit dot appears only after docking.
- **Contracts.** [Take a contract](#a-clean-cut) to see its seal and count.
  Release the other controls, then tap Down to open the highlighted contract
  in the Journal. On the keyboard, press 1, 2 or 3 to open a specific
  occupied slot. Esc or B returns to play.
- **Combat.** In `make reedbank`, take a hit to see the red HP globe fall.
  Watch the gold XP bar and level as you defeat three Dewclaws. For a
  quicker skill test, run `make orchard` for Palm Wave (6 MP) or `make sluice`
  for Heavy Strike (8 MP). Tap L or controller Y. The blue MP globe drops
  and the prompt goes from gold **WAIT** to mint **READY**. Keep using
  Heavy Strike until **Low MP** appears. Its **8 MP** cost stays visible
  above the warning.

The square icons show movement, jump, travel or inspection, and the menu.
After [binding a skill](#learn-and-bind-a-skill), switch between keyboard
and controller. Prompts follow the last device used. The keyboard shows L.
On the controller, **MAIN** shows both Y and your assigned button combination.
Hold the assigned triggers to check the button. On an unbound layer,
release the triggers to return to **MAIN**.

## Find your way

Tab or controller Back pauses play and reopens the last tab. From Character,
Enter or A finds the relevant Journal entry. X opens the route map. Browse
with Left and Right. The diamond follows the tracked destination. Visiting
an area adds its local map.

- Select a hunt on **Glasswater**. A tracked contract can name the
  destination before you arrive. The hunting card appears only after
  your first visit. Compare the suggested hunter levels with your own
  and check the creature’s rank separately.
- At level 0, try Reedbank Trail (0–1) and reach Bellfruit Orchard (1)
  without training. Check for **Below range**. At Hollow Sluice (1),
  time a jump past the tough ram. The suggestions never block travel.
  After levelling up, check that all three visited grounds show
  **In range** and the ram is still tough.
- Press Enter or A on a visited stop to open **Local**. Use Left and
  Right to inspect exits, people and landmarks in order. The gold ring
  marks your selection. The mint arrow tracks your position only on the
  current map. Check the upper shelves and lower path on Reedbank Trail.
  The vein appears here only once you find it in the field.
- Check the east exit on your first visit to Glasswater Landing. Its
  position identifies it until you cross. A contract can name a hunting
  ground while the connection to it is still unknown.
- Select an exit to preview the other side. A question mark keeps an
  unknown route hidden. Published routes show a landscape in advance.
  Press Enter or A to browse through a known exit to a visited area.
  Esc or B returns to Glasswater with that stop selected.
- Check the koi ferry in both directions. Its single door shows the
  arrival shore. While aboard, compare the departure countdown, the
  docking countdown and the docked prompt. Close the menu to let time
  pass. Use Up in the field to board or step ashore.

- Press Esc or B from Glasswater to see **World**. Move between region
  names with the arrows, D-pad or left stick. The gold outline follows
  the selected region. The mint ring stays on the traveller’s shore or
  follows the koi ferry.
- Press Enter or A to inspect a region. Use Left and Right to compare sites.
  Only the selected site gets a gold circle. Diamonds mark cities and
  circles mark towns. In the Reed delta, select
  Caelbridge and press Enter or A to reopen the route map.
- On the Basalt shore or Reef shallows, check the dotted ferry line. The
  service is charted, but the docks are still uncharted. Turn map motion
  off in Settings to freeze both charts' paths.
- Esc or B backs out of inspection to World and again to Character.
  X from any map finds your current stop on the Glasswater chart.
  Back or Tab closes the menu. Browsing leaves play paused and reveals
  no new hunts, exits or stations.

Use Q and E or the shoulder buttons for other tabs. Inventory is the
illustrated grid: one loaned Gauge Ring (+2 Attack, +1 Defence, no level
needed), the contract counts and the orchard letter once filed. Press Enter or
A on the ring to equip it to Ring 1 or Ring 2, which replaces what is worn;
the dialog also removes a worn ring, and on an empty Gear grid Enter or A
opens it. Y or Y-button compares the other ring. The kit lasts through
travel, defeat and reopening, and a restart gives it back. [Skills](#learn-and-bind-a-skill) lets you
preview, learn and bind your first skill.
Professions records field observations. Social lists contacts in visited
areas. Changes in **Settings** last until you quit.

| Setting | Keyboard | Controller |
| --- | --- | --- |
| Minimap | C | ZL |
| Quest tracker and its shortcuts | Enter | A |
| Your skill effects (100%, 50%, 0%) | Space | ZR |
| Route map path animation | X | X |
| Music quieter / louder | Left / Right | D-pad left / right |
| Sound effects quieter / louder | Down / Up | D-pad down / up |
| Station ambience (starts off) | Y | Y |

Hiding the tracker leaves the Journal and map marker intact. At 0% skill effects,
hit a dormouse once and back away. Look for **!** when it recovers from
the hit and starts chasing you.

## Hear the first fight

Run `make reedbank`. Walk right until a Dewclaw approaches. Swing early with J
or X to hear the sleeve move through air. Hold the button as it closes in.
Listen for the short shell scrape on each hit, the thump of the Traveller’s
jacket when the two collide and the longer collapse when the Dewclaw falls.
The music continues through the fight. Walk back to Glasswater Landing to
hear the music stop. Return to the trail to pick it up again.

Press Tab or Back. From Character, press Q or the left shoulder button to
open Settings. Music starts at 70% and SFX at 80%. Each tap changes the
level by ten percentage points. At zero that channel is silent. Press Tab
or Back to resume and hear the new balance. The station switch controls
the platform crew, machinery and train. Footsteps follow SFX everywhere.

## Watch the platform crew

At Central Station, wait eight seconds by the carriage. Look for a page
turning, two pulls of the lift wheel and a curl of steam from the valve.
The carriage has a separate steam cycle.

Walk halfway to the conductor and stop for a beat. He should tip his
cap once and keep his attention on you. Step closer, press J, then
Enter. The crew pauses for the conversation. Walk back to the
train and approach again to repeat the greeting.

The new ambience is confined to the station. To play on a native machine
without an audio device, run `ARCANE_NO_AUDIO=1 make caelbridge`.

## From the train to the quay

Run `make caelbridge` for the full route. All eight areas now have
illustrated scenery ready for playtesting.

1. Walk right past the floating trunk to the sunlit arch. Tap Up when
   the blue floor plate turns gold.
2. Enter Founders’ Plaza. *Under the Canopies* fades in at the arch.
   Walk past the fountain, Commission desk and lift. The music continues
   through a conversation with the clerk. Take the arch under the koi
   pennant to the ferry terminal. The market music stops there.
3. For a short round trip, use the left exit at the terminal, then the
   market arch on the left of the plaza. Check that the HUD names the
   destination as you step onto each plate.

See the [city scenes and replay](../../art/scenes/expedition-station/).
The traders and lift are scenery. Press V to switch between
the illustrated route and the blockout at the same point in the trip.

## A Clean Cut

The [first contract](first-contract-v1.md) is optional. Try one trip
without directions and see where you want to go after the fight.

1. Look for a speech bubble at Central Station. Tap J beside the conductor
   for directions or head straight to Founders’ Plaza.
2. Walk past the fountain to the Commission clerk. Tap J and then Enter.
   Choose **Take contract** or **Maybe later** with Left or Right and Enter.
   You can return to the desk at any time. Talking pauses the trip.
3. Follow the koi pennant and cross by ferry. The pier steward is near
   the ship at Glasswater Landing. Head right to Reedbank Trail.
4. Defeat one Dewclaw while the contract is active. The seal reaches
   **1/1** and the compass says **Report at the pier**. Earlier kills pay XP
   but do not count for this job. You can train longer or keep exploring.
5. Return to the pier steward. Choose **Give report** to finish or
   **Later** to keep the report pending. Speak again for the clue about
   the orchard fruit. The clerk and conductor remember the shipment too.

Press Tab for the menu. From Character, press Enter to reach the Journal. Use Left and Right to switch between Active, Available and
Completed. A report stays Active at 1/1 until you deliver it. In Active,
Enter changes tracking, X returns to the game and Y opens the abandonment
prompt. **Keep quest** is selected first. Abandoning clears the contract
and its tracker slot. To try again, return to the clerk for a fresh hunt.

A defeat keeps the job and any pending report. Restarting clears both.
The reward is the orchard clue and a completed entry. The fight pays
normal XP up to the level cap. Reporting gives no extra XP or items.

## Under the Rind

After reporting **A Clean Cut**, speak to the pier steward again.
For a shorter playtest, use `make landing` to start at Glasswater Landing
with the first report filed. Walk a few steps right to the steward.
This practice start has fresh patrols and zero XP.

1. Press J, advance with Enter and choose **Take contract**.
2. Follow Reedbank Trail east past the willow. Take the lower path in
   Bellfruit Orchard. Defeat one leaf-tailed dormouse and tap Up by the
   bitten core under the picking shelves. Either order works.
3. Compare the three fruits in the close-up. The hunt pauses until you
   close it. Check the Journal after either finding to see what remains.
4. Return west across Reedbank to Glasswater Landing. Choose **Give report**
   to finish, or **Later** to keep exploring. Check the steward’s advice
   and the clerk’s reaction on your next trip to the market.

See the [story and playtest question](orchard-contract-v1.md).
The [pier replay](../../../internal/expedition/testdata/rind.json) uses
`ARCANE_EXPEDITION=landing` with the capture driver below. It reaches
both findings and the report without taking damage. The expedition tests
also play both jobs in sequence from the station.

## Against the Flow

Speak to the steward after **Under the Rind**, or start at the pier with
`make current`. The practice run starts with both earlier reports filed
and zero XP. Walk a few steps right, tap J and accept the investigation.

1. Go east through Reedbank and Bellfruit Orchard. Climb both ledges at
   Hollow Sluice. Tap Up at **Watch**. Look at the symbols above the falls.
2. Jump past the ram or fight it. At the far arch tap Up beside the brass
   wheel. Follow the clue from the ledge. A wrong choice is safe to retry.
3. Close the message. Compare the two spillways and the orchard water
   on the way back. At Glasswater Landing, choose **Give report**.
4. Read the pickers’ note and talk to the steward again. Ride home to
   hear from the clerk and see what the conductor is carrying.

See the [story and state changes](against-the-flow-v1.md). For captures,
use `ARCANE_EXPEDITION=current` with [the first leg](../../../internal/expedition/testdata/current.json).
[The second leg](../../../internal/expedition/testdata/current-return.json)
continues the same session. Run both together with
`go test -count=1 -run TestSluiceContractReplay ./internal/expedition`.
The capture driver alone starts a fresh game on each invocation.

## Ride the Koi Ferry

Run `make ferry` to start at the terminal with the normal starting
equipment. Hold R to restart at the ticket clock.

1. Find both tips of the tail, then walk right beyond the boarding
   hall to see the whole face. Walk back until the floor plate turns
   gold. Tap Up to board for Glasswater.
2. Walk past the tea seller to the telescope. Look back through the
   middle windows as the city gives way to suspended gardens. The
   seller, passengers and telescope are scenery. The clock stops
   when you pause the game.
3. After docking, return to the left door and tap Up. On the pier
   head right for Reedbank or board the same ship to sail back.
   Try holding Up while the ferry docks. Release and tap again to exit.

See the [three scenes and camera notes](../../art/scenes/expedition-terminal/).
The [ferry replay](../../../internal/expedition/testdata/ferry.json)
uses `ARCANE_EXPEDITION=terminal` with the capture driver below. It checks
the door at the end of the countdown, the moving windows, boarding
both ways and the return to the quay.

## Illustrated hunting grounds

Start at level zero with `make reedbank`. For a level-one start, run
`make sluice` for Heavy Strike or `make orchard` for Sweep. All three
starts let you explore the whole route. Hold R for one second to restart
at the chosen hunt. Defeat still returns the traveller to the plaza.
Use V to compare the illustrated hunts with the blockout during play.

### Reedbank Trail

- Turn left on the pier and tap Up to return to Glasswater Landing.
  Head right to train. Defeat three Dewclaws to
  [learn your first skill](#learn-and-bind-a-skill).
- Jump from the bank beyond the second patrol. Climb the five bright
  grass edges and walk across the top of the grotto. Watch the HUD
  for a discovery. The vein then appears on **Local** only. There is
  nothing to collect in this trial.
- Look for the last Dewclaw from the fifth shelf. Step down and wait for
  it to turn away, then jump right. Take the exit under the great willow.
  Return at ground level over the rope bridge and through the arch.
- The [trail replay](../../../internal/expedition/testdata/reedbank.json)
  uses `ARCANE_EXPEDITION=reedbank` with the capture driver below. It
  covers both paths in 1,982 ticks without damage. Compare `last-bank`
  and `east-approach` to check the final patrol from both sides. See
  the [seven camera stops](../../art/scenes/expedition-reedbank/).

### Hollow Sluice

- Walk right, jump onto the two watch ledges and look for the brass
  diamond in the floor beyond the upper ledge.
- Stand above the diamond. When the ram reaches the near end of its
  patrol and turns away, press Right and Space together. Keep walking
  to clear the horns. Turn around at the sunlit lookout and try the
  same jump to the left from the second diamond.
- The [Sluice replay](../../../internal/expedition/testdata/sluice.json)
  climbs both ledges, jumps from both diamonds and returns through the
  west exit with 100 HP. Use `ARCANE_EXPEDITION=sluice` with the capture
  driver below to reproduce it.
- At default tuning the first turn near the west diamond occurs on
  tick 414 from practice spawn. Starting the jump 22 ticks after that
  turn still clears the ram. A 23-tick delay costs 25 HP.
- For a fight, hold Right from spawn and press L on tick 207. The
  [practice test](../../../internal/expedition/sluice_test.go) checks
  for 60 HP on the ram and 100 HP on the traveller at tick 215.
- See the [Sluice assembly](../../art/scenes/expedition-sluice/) for
  the three camera stops. Check the ram’s horns against the jump path.

### Bellfruit Orchard

- Jump from the approach onto the first shelf and follow the five tops.
  Return on the high route from Hollow Sluice.
- Stay low and strike the pair together, then step left to avoid contact.
  The [practice replay](../../../internal/expedition/testdata/orchard.json)
  holds Right from spawn and presses L on tick 156. Both dormice should
  have 20 HP at tick 164, and the traveller 100 HP after retreating.
- The [orchard assembly](../../art/scenes/expedition-orchard/) uses the
  approved concepts as art direction. During **Under the Rind**, Up
  inspects the bitten fruit. It stays on the ground after inspection.

## Learn and bind a skill

Run `make reedbank` for a quick test. Hold J or controller X near a Dewclaw.
Three kills give you 30 XP, level 1 and one skill point. **Heavy Strike**
deals 20 damage to one foe for 8 MP. **Palm Wave** (also called **Sweep**)
deals 10 damage to each foe in reach for 6 MP. You can learn one per run.

1. Press Tab or Back. From Character, press E or the right shoulder button
   twice to open Skills. Use Up and Down to preview each attack. Y pauses
   or resumes the preview. Patrols and mana recovery stay paused throughout.
2. Press Enter or A on your choice. **Cancel** starts selected and keeps
   your point. Press Right, then Enter or A to learn.
3. Outside combat, press X on your learned skill to open **Bindings**.
   Left and Right select ZL, ZR or both triggers. Up and Down select a
   face button. Enter or A assigns or moves the binding. Y clears the
   focused slot. You cannot edit while swinging, recovering from a hit
   or being chased.
4. Close the menu with Tab or Back. In a hunt, tap L or the top face
   button to use the skill. Both still work with a binding. Each skill
   swing costs MP once, even on a miss. Press again after recovery.

You can also spend the same point in the field. Press Enter or tap Start,
choose with Left or Right and press Enter or A to learn. Esc or B cancels.

On a standard controller, Y is at the top, X on the left, A at the bottom
and B on the right. The [trial binding grid](../../ui/behaviour.md#skills-and-bindings)
uses **X (top)**, **Y (left)** and **A (right)** for its nine combinations.
The bottom button still jumps.
For **ZR + X**, hold the right trigger first, then tap the **top** button
(standard Y). Check the binding on the HUD.

Holding the skill button through a menu or an exit never starts a new
swing. Release held controls after closing the menu, including triggers.
After a crossing, tap the face button again to attack. Travel and defeat
keep your skill and binding. Restart clears the binding and restores
the chosen start’s skill and Journal.

## Offline play

For an offline desktop browser playtest, run the following command at the
repository root and open the resulting file in a WebGL-enabled browser.
Use H for help and to restart from any hunt, the pier, the terminal or Central Station.
Help pauses the trip. Press H or Esc and release held controls to resume.
Each starting link begins a fresh run. The file also accepts a starting
fragment such as `#current` when opened.

```sh
python3 tools/play/orchard.py --start station /tmp/Caelbridge.html
```

Use `--start landing` for the second contract, `--start current` for the
third, `--start reedbank` for the trail, `--start sluice` for the ram,
`--start ferns` for the [forest playtest](../fern-pools/brief.md#game-playtest)
or `--start terminal` for the quay. Omitting the option starts in the orchard.
Use `--start old-waterline` or any of the [Set 2 ground IDs](../world-map/hunts-2.md#play-in-the-game)
for an empty traversal playtest. Press H to switch between all ten.

## Original blockout

On 20 December 2026 the owner gave the go-ahead to build the solo blockout
from [production proposal 1](production.md) at `2e1eda4`, carried into this
branch at `8f94011`. This authorizes testing the [layout](layout.md) and
[encounters](gameplay.md). The original plan and decision fields preserve
the review as presented. The eight paintings are visual references.
The original shapes remain available with V. The owner has since accepted
the animated art across all eight areas. Physical controller testing remains
open.

## Start

`make game` and `go run ./cmd/game` start at Central Station by default.
`make caelbridge` selects that start explicitly. Use the default tuning
to reproduce the timings. The route has its own embedded maps. Run
`make pump` separately to compare the original pumping-station expedition.

| Action | Keyboard | Standard controller |
| --- | --- | --- |
| Walk | Left or Right | D-pad or left stick |
| Take a marked exit | Tap Up | Tap Up on the d-pad or tilt up |
| Jump | Space | A |
| Talk beside a speaker | Tap J | Tap X |
| Choose a reply | Left or Right, Enter | D-pad left or right, A |
| Leave a conversation | Esc | B |
| Inspect fruit, watch the water or operate the wheel | Tap Up | Tap Up on the d-pad or tilt up |
| Attack in a hunt | Hold J | Hold X |
| Learn in the field at level 1 | Enter, Left or Right, Enter | Tap Start, Left or Right, A |
| Open Skills from Character | E twice | Right shoulder twice |
| Use the skill | L | Y |
| Open a visible tracked contract | Down or 1–3 | D-pad Down |
| Pause for the menu | Tab | Back |
| Restart the whole trip | Hold R for one second | Hold Start for one second |

## Try the loop

Run `make loop` from the repository root. Start at Central Station with
the usual equipment. This playtest adds a second way between the pier and
the orchard. Only this build includes the extra entrances. Restart clears
discovery and keeps the playtest route. Use `make game` for the regular trip.

Give a first-time controller player this goal before showing the route.

> Reach Bellfruit Orchard without accepting a contract. Find a different
> way back to the pier and sail home. Show which way you came on the map.

Record whether the player finds the alternative unaided, which prompt or
map helped and where they hesitated. Record the device, display and build
separately for PC and Switch. Physical controller results are still open.

### Route checks after the first attempt

1. Cross Reedbank Trail to Bellfruit Orchard. Open **Back → X** on
   arrival. Both places are familiar but there should be no direct line
   between Landing and Orchard.
2. Press **B** for World, **X** to return and **A** for Local. Inspect
   **East exit 1**. Close with **Back**. Continue across the orchard and
   tap **Up** on that plate, below the last shelf. Check for the new
   line and the orchard preview on the pier's Local map.
3. Restart. Take **East exit 1** at the pier before entering Reedbank.
   Return through Reedbank. The pier compass should point left to Orchard
   and right to Reedbank. Both trips work at level 0.
4. On each sailing, open Local during the countdown. Check the arrival
   shore. Wait in the menu and confirm the clock only resumes after
   closing it. Use the left door once the ferry docks.

## Try a round trip

1. Walk right from the train. Stand on the blue footplate until the prompt
   turns gold. Press Up. In the plaza take the exit beyond the fountain.
2. On the quay follow the forked tail to the open arch. Press Up to board.
   Move about the cabin or jump. The three-second countdown and ten-second
   crossing run only during play. Once docked, release Up and press it
   again at the **left** door. The return trip uses the same door.
3. At Glasswater Landing go right to Reedbank. Try crossing without a hit.
   Then try training on three Dewclaws. Choose Sweep for a group or Heavy
   Strike for the ram. Leave while a creature is down and revisit it.
   Inactive areas freeze. The high bank over the grotto has a discovery.
4. Jump through the Orchard shelves and land from above. Walk off an edge
   to descend. The lower path puts both dormice within reach of Sweep.
   Step back after the hit to avoid contact.
5. Watch the ram change direction from the Sluice ledges. Jump toward it
   with room to clear the horns or fight it. At the lit lookout turn
   around. Return to the ferry and take it back to the city.

A defeat sends you to the plaza at full health with your skill intact.
Restarting or closing the game clears the run. There are no fares, shops
or harvesting in this test. The level cap is one.

## Verify the build

Run `go test -count=1 ./internal/expedition`. The two round trips use
the same parser as the box test. Each runs twice and compares named
checkpoints. The outward and return scripts cover 6,605 ticks with all
14 transfers, no attacks and 100 HP. Training and recovery cover 5,312
ticks including a frozen respawn, Sweep, defeat and another crossing.
The second script in each pair continues from the first without resetting.
No teleport or debug removal is used in those journeys.

The [contract replay](../../../internal/expedition/testdata/contract.json)
checks 20 points from the station greeting through the report and the
clerk’s acknowledgement. Other tests cover skipping, declining, abandoning,
restarting, reaching the level cap and recovering after a defeat.

Run `go test -count=1 -run TestCaelbridgeSkillsReplay ./internal/menu`
for the [Skills replay](../../../internal/expedition/testdata/skills.json)
with simulated controller input. Use `ARCANE_EXPEDITION=reedbank` for
native capture. Its 23 checkpoints cover cancelling, learning Palm Wave,
binding ZR + X, holding it across the pier exit, the combat lock, defeat
and restart.

For native screenshots, run the four independent starts in the existing
headless capture driver. This example uses a temporary folder on Linux.

```sh
out=$(mktemp -d)
go build -tags ebitenginevmguest -o "$out/game" ./cmd/game
(cd factory/capture && go build -o "$out/host" .)
for run in outward training contract skills
do
  start=caelbridge
  if [ "$run" = skills ]
  then
    start=reedbank
  fi
  mkdir "$out/$run"
  xvfb-run -a "$out/host" -env "ARCANE_EXPEDITION=$start" \
    -scenario "internal/expedition/testdata/$run.json" \
    -out "$out/$run" -sock "$out/$run.sock" -- "$out/game"
done
```

For the human playtest, record the build, device and display. Watch whether
a first-time player understands boarding and docking, sees the next safe
landing before a jump and chooses to return to a favourite hunt. Test a
disconnect, the return ram jump and skill choice on a physical controller.
Record PC and target hardware results separately.
