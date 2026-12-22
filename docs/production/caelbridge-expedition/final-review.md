# Glasswater expedition review

**20 December 2026 · Solo prototype · 640 × 360**

The route works end to end on the scripted PC build. It is ready for an
owner playthrough. A first-time player has yet to confirm that the route
signs, clues and difficulty work without directions.

## Evidence

| Check | Result |
| --- | --- |
| [Full story](../../../internal/expedition/sluice_contract_test.go) | Starting at the train, the simulation filed all three reports and returned to the train in 10,099 ticks. It finished with 90 HP, 20 XP and the feeder shut. It used the real patrol positions on repeat crossings. |
| Last contract from the pier | Across 5,402 ticks, the traveller crossed the ram twice and returned home with 100 HP, zero XP and no attacks in the hunts. The replay tried the wrong gate first. The same 38 native captures matched byte for byte with keyboard and simulated controller input. |
| Recovery | Tests cover refusing work, reaching the wheel early, changing tracking, abandoning, defeat, checking the seal again and restarting. The final gate stays shut through defeat and abandonment. |
| Native menus | Reviewed all eight tabs, the completed letter, known and unknown map stops and controller prompts. Hid and restored the active objective at the pier. Tested the map with stationary input, held directions and a simulated disconnect. |
| Desktop browser | Opened the packaged HTML offline in Chromium at game resolution. Checked the seven starts, help, contract acceptance, Journal and Map. The complete story run above used the native simulation. |

## Issues found and corrected

- Standing beside the wheel could miss the interaction at the arch. The
  activation area now covers both. The Watch prompt also moved above the
  leaf instead of hiding the clue.
- The standalone menu studies showed unrelated items and incorrect
  controller bindings. The expedition now shows the actual journey and
  only the two working trip settings. Returning from the chart with
  Esc or B goes to Character, as it does from Journal.
- The browser help originally let the game run. It now pauses the trip
  and waits for held controls to be released before resuming.
- The required hunts finish ten XP short of the first skill. The hunt
  HUD now shows the remaining XP. A player can choose to train or go
  straight to the ending.

## What to watch in the next playthrough

1. **Repeat crossings.** The steward asks for three returns across Reedbank.
   Watch when players start to resent that distance or lose health on the
   return. The high route gives practice a purpose. The scripted timings
   do not measure enjoyment.
2. **Reading the water.** The correct gate is the first choice, so a player
   can succeed by advancing through dialogue. Ask which gate they closed
   and why the river still runs. Observe whether they spot the shutter
   after dismissing the message.
3. **Learning to fight.** Finishing without a skill is intentional. Check
   whether players notice and try the optional third fight. Try the ram
   both ways with a real controller and check its turn cue on a small screen.

The build has no persistent save, network play, gathering or shop economy.
The character kit, field notes and contacts are references. Quest progress
and visible cargo last for the run. The two preferences last until exit.
No physical controller, Switch hardware, player accessibility study or
target performance measurement is covered by this review.
