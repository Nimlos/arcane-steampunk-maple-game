# The first trip from Caelbridge · gameplay proposal

**Decision for the owner.** Try one reversible route in a separate solo
playtest. Can a new player reach the far arch without fighting, then return
to a chosen hunting spot and use a skill there? A fork after Reedbank would
offer earlier choice but needs two distinct entrances and more return tests.
Keep the [pumping station](../../box-playtest.md) as the independent proof
of a suitable hunt beyond a difficult crossing.

The [eight approved concepts](brief.md) establish the look. These proposed
rules and [positions](layout.md) await review. Follow [studio direction](../../studio-direction.md#caelbridge)
for the full opening, including the train journey, Commission registration
and contracts. Start this test on the platform and finish the outward leg
at the sluice lookout. Leave the other districts and quest systems for later.

## How the trip plays

At a marked exit, show a subtle local cue and destination. Use a fresh
**Up** press while grounded. Walking through, knockback, holding Up between
maps or closing a menu cannot trigger travel. Make the return cue visible
from each arrival. When the [map](../../design/movement-and-world-navigation.md#map-exits-and-orientation)
is connected, show visible exits with the same blue dot. Keep monsters
and resources off it. Fight only in the last three maps. In the first five,
allow movement, jumping and menus, suppress attack and skill use, and
require a fresh press on returning to a hunt.

| Map | What to do | What to read |
| --- | --- | --- |
| Central Station | Leave the train platform through the bright arch. | The conductor and lifted trunk show a working station. No conversation gate. |
| Founders’ Plaza | Meet at the fountain. Follow the koi pennant to the terminal or turn back to the station. | Reserve a separate approach to the Commission. Stairs, lift and Commission access have no travel cues in this test. |
| Koi Ferry Terminal | Walk past the clock to the open boarding plate. Tap Up to board or return to the plaza. | Keep the attendant clear of the entrance. The kiosk is scenery. |
| Aboard the Koi | Walk from the tea cart to the telescope. Return to the left door to alight. | Watch the city recede and the violet current emerge. Reverse the scenery on the way home. Keep both props scenic. |
| Glasswater Landing | Regroup on the pier, walk toward the reeds or board for town. | Let players wait here indefinitely without a hit or forced transfer. |
| Reedbank Trail | Practise on three separated Dewclaws. Explore the optional high route or stay low. | The hidden vein rewards a detour with a discovery flag. Hold collection and refresh for the professions work. |
| Bellfruit Orchard | Draw two foragers together for Sweep or cross above their patrol. Return to Reedbank to train. | Follow the roots to the picking shelves. The small door stays scenery. |
| Hollow Sluice | Watch the ram turn. Jump past it, fight it or retreat. Reach the lit arch, then cross back. | The arch frames a lookout. Avoid an exit cue until there is another destination. No kill requirement. |

### Boarding in either direction

Record the departure shore once. Up on the plate enters the cabin and
commits to the other shore. Use one clock at 60 Hz. Count active steps
after boarding. Steps 1–180 show a three-second departure countdown,
181–780 move the view for ten seconds, then the door opens. Accept a
fresh Up at the door from step 781. Waiting aboard at arrival is safe.
Pause the clock when the world pauses. At 150 px/s, going from x96 to
x624 and back to the door at x48 takes about 7.4 seconds, leaving time
to look outside. Test with a slower player and someone who never moves.

Use a prepaid test trip with no currency deduction. Record first visits
and the vein once per run. Hold economic rewards for this test so three
ordinary defeats still measure advancement. The full game retains
[discovered stations and modest fares](../../studio-direction.md#recognition-and-discovery)
and [one-time discovery XP and reputation](../../design/exploration.md).
Recoverable return fares, schedules, persistent claims and exact rewards
need design before release.

## Hunting and recovery

Reuse the [current tuning](../../../data/tuning.json) and
[simulation rules](../../../data/README.md#tuningjson) for comparison.
Timing below counts active simulation ticks. The moth only moves in a
scenery preview. Hold flying combat and keep it out of the enemy roster.

| Ground and marker count | Body in px | HP / basic hits | Contact / XP | Roam → chase in px/s | Turn / stagger / respawn |
| --- | --- | --- | --- | --- | --- |
| Reedbank · 3 ordinary Dewclaws | 20 × 16 | 30 / 3 | 10 / 10 | 30 → 60 | 30 / 12 / 300 |
| Orchard · 2 ordinary leaf-tailed dormice | 20 × 16 | 30 / 3 | 10 / 10 | 30 → 60 | 30 / 12 / 300 |
| Sluice · 1 tough river ram | 40 × 32 | 80 / 8 | 25 / 25 | 45 → 75 | 45 / 8 / 600 |

- Roam and pause at patrol ends. No lunges. Proximity and contact leave
  the animal roaming. Only a surviving strike causes pursuit. Show its
  health bar, push up to 8 px ordinary or 4 px tough and suppress contact
  during stagger. Resume pursuit until the player's feet leave its area.
- Start at 100 HP. Use the existing 2 px player contact inset. A clip
  shoves up to 18 px over 12 ticks without steering and grants 60 ticks
  of protection from all foes. Keep the player bar visible. Resolve attacks
  before contact. Only defeats by attack pay XP. Respawn at the original
  marker with full HP after five or ten seconds.
- Basic does 10 damage, so hits to defeat equal HP divided by 10 here.
  At 30 XP stop at level 1, award one skill point and bank five attribute
  points once. Choose Heavy Strike for 20 to one target or Sweep for 10
  to every target in reach. Use the approved PalmWave clip for Sweep.
  Both resolve on tick 8 and cool down for
  120 ticks. Basic remains available between uses. Hold further progression
  and drops. Repeating a hunt at cap tests feel and route choice only.
- Carry health, progression, cooldown and protection between maps.
  End pursuit on exit. Freeze inactive maps, including wounded monsters
  and respawn timers. Re-entry gives no free heal or fresh spawns.
  Defeat returns the player to the plaza fountain with full HP and progress
  intact. A fall uses the local spawn. Defer the full game's XP penalty
  until beginner protection is settled.

## Creature sheets to review before production

Reuse the [ordinary Dewclaw](../../art/studies/glasswater-ordinary-Dewclaw/)
and [approved motion](../../art/motion/). Check its pincer, eyes and bead
against bright reeds. Keep the [moth study](../../art/studies/first-crossing-motion/moth.png)
above the route and away from combat cues.

Request two separate side views beside the 48 px traveller with upper-left
lighting, 64 × 64 cells and feet at (32,56). For each, compare idle, patrol,
turn, chase, hurt and defeat in both directions. Check feet on row 55, fit
inside the proposed contact rectangle, and hold defeat until respawn.
Use the [existing pose timing](../../../internal/creatureview/creatureview.go)
as a starting point. The two sheets need independent owner approval.

- **Dormouse.** Crouch at fallen fruit, keep one pale ear and a curled green
  leaf tail visible against the roots. Flatten the tail in recoil. Two
  silhouettes must remain distinct with a 4 px gap.
- **River ram.** Brace dark hooves beneath a pale chest and a broad bronze
  horn. Lower the head as it turns and rock back when hit. Keep the horn
  inside 40 × 32 so a jump that looks clear is safe.

## Evidence to collect

1. Walk both ways on a controller without combat. Try Up before arrival,
   hold it through docking, then release and press again. Repeat visits
   must never duplicate discovery. Ask where the first danger begins.
2. Let a Dewclaw clip a jump. Check one HP loss, steer clear and hit it.
   Watch pursuit stop on retreat. Leave during respawn, return and verify
   the remaining delay. Three ordinary defeats should unlock the choice.
3. On a fresh Orchard entry with Sweep learned, start at x96, hold right
   and press skill on active step 156, counting from one. With x480 first
   in marker order and x640 second, both took 10 damage on step 164 from
   x506. Both had 20 HP and pursuit set. Compare two follow-ups on step
   176. Continuing right left the player at x536 with 90 HP. Holding left
   from step 165 reached x476 with 100 HP. These are temporary flat tests
   at `ac599c0` using the [ram fixture](layout.md#ram-replay) with the
   Orchard spawn, ordinary markers and shared area [352,768) instead.
   Keep the default directions, learn Sweep before stepping and recheck
   once the playable map and animations exist.
4. Compare a clean ram jump in each direction with fighting from the
   approach. Heavy should leave 60 HP on its first hit against 70 for
   Basic. If waiting just outside the patrol dominates every attempt,
   retest the patrol endpoint before changing damage. Verify defeat,
   return travel and the retained skill. Record whether players chose to
   retreat before the fourth unprotected ram contact.
