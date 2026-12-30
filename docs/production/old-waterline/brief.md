# The old waterline · N10/L1

## Experience

The stalls at the Lake exchange follow the retreating lake. The mooring posts stayed behind. Meet a friend under the chain at twilight, sweep the shoals together and race back to the market scales with dry boots. Proposed Inland sea hunt for levels 75–105.

## Route

Allow five 640 × 360 screens over 3,200 px. Keep length, levels and links provisional. Test both climbs with the 48 px Traveller.

- Leave the weighhouse on the left. Keep screen one clear beneath the paired posts. Begin hunting beyond the striped staff.
- On screen two, sweep the gravel beside the first shoal. End pursuit before the loading stages.
- On screen three, jump onto three one-way timber stages with 144 px tops and 32 px gaps. Climb 48 px from either end and another 48 px to the middle. Leave 72 px clear at both ends. Keep clear ground visible below every gap for recovery.
- Screen four opens onto a second long shoal. Break off at the last patch of flowers.
- Turn on screen five’s empty headland. Spot your partner from the high stage or walk home on the continuous bank. Follow the shells back under the chain to the scales.

## Landmarks

Keep the pearl strand just above the gravel at y256. The staff measures the lake today. The shells mark its height months ago. Keep the chain fixed behind the path.

## Audio

Fade the market into a low horn and a rolling synth bass at the posts. Reverse on leaving. Carry the loop through the turn. Let small waves knock shells together below the path and vary the long calls from the islands.

Reuse firm steps on gravel. Try a hollow timber knock on the stages. In either direction, play a scrape on push-off and a heavier contact on the landing material. Skip the scrape on falls. On repeat sweeps, check that a confirmed hit cracks clearly above the shells and taking damage gives a deeper thump.

## Art inventory

Estimate 23 unique pieces for screen one, with 5 reuse candidates, 4 adaptations and 14 new pieces. Repeat placements count once.

- 7 distant layers. Add sky, crescent, clouds, hills and islands. Adapt Glasswater water-surface.lua. Reuse fern-pools glitter.lua.
- 5 mooring pieces. Add a 180 px banded post, brass ring, brass chain and staff. Reuse fern-pools ring.lua for ripples every three seconds.
- 7 bank pieces. Adapt fern-pools bough.lua and bank.lua. Reuse grass.lua. Add gravel, two shell clusters and swaying flowers.
- 4 foreground pieces. Reuse fern-pools boulder.lua and stone.lua. Adapt current.lua for slow ripples. Add trailing leaves.

## Review

Can you trace the former shore through the grass at gameplay scale?

## Environment commission

On 30 December 2026 the owner approved the painting in `old-waterline-concept.1`
for the first environment pass. Use the [registered target](../../art/targets/old-waterline-v1.png)
for view 1 of 5 at camera X 0. Shell strand beneath chained posts and the distant measuring staff must remain legible
at 640 × 360. Keep the 48 px Traveller clear at y256.
The movement sketch is a scale guide. Scene approval, the full route,
encounters, audio and game integration remain separate.

Visual target: old-waterline-v1

### Walkable assembly · 01

The [scene](../../art/scenes/old-waterline/scene.json) covers the full
3,200 px. Spawn beneath the chain at (160, 256). The original pair of
posts carries four rings. Only the inner pair supports the chain.
The lake gauge marks the transition to the first shoal. A saffron sail
and a striped beacon distinguish the two hunting stretches. The willow
marks the quiet turn. Follow the empty shells back to the market.

| Camera X | Stop | What to check at 1× |
| ---: | --- | --- |
| 0 | Paired posts | The Traveller fits beneath the chain. Ripples stay centred on the gauge. |
| 640 | Gravel shoal | Find the sail and read the dry lane against the reflections. |
| 1280 | Loading stages | Jump each gap in both directions. Drop to the bank and continue. |
| 1920 | Long shoal | Find the beacon and follow the flowers to the end of the chase. |
| 2560 | Peninsula tip | Turn under the willow and walk home without the ledge overlay. |

All three timber tops moved 8 px right from the concept sketch to match
the 16 px terrain grid. Their half-open intervals are [1360, 1504) at y208,
[1536, 1680) at y160 and [1712, 1856) at y208. This leaves 80 px on the
left and 64 px on the right of the stages within the middle view. The
entire bank supports a missed jump. The [route record](../world-map/hunts.json)
feeds both previews and the isolated native export.

The original 23 pieces all appear in the opening view. A continuous meadow
backs the sparse grass and covers the post feet. The route adds a skiff,
one stage drawn three times, a beacon and a willow. That makes **28 unique
pieces in 119 placements**. The tally includes 19 original drawings, four
adaptations and five unchanged Fern Pools inputs. The Traveller and roster
study are separate. See the [placement notes](../../art/scenes/old-waterline/README.md)
for the loops and handoff.

### Separate roster study

Switch on **Ordinary Dewclaw preview** to inspect two
[Ordinary Dewclaws](../monster-library/dewclaw.json) per shoal. Their
freshwater habitat and low walking profile suit the gravel. Watch for the
raised eyes against the rim of the path. The preview places them at x736–928
and 1008–1184 near the sail, then 2016–2208 and 2288–2496 near the beacon.
Keep the entrance, stage approaches and peninsula clear. Retreat toward
the posts or break away across the high stage. Each patrol reverses in place.

The [River Ram](../monster-library/river-ram.json) belongs on rocky riverbanks.
The [dormouse](../monster-library/leaf-tailed-dormouse.json) favours fruit
groves. The [Lantern Moth](../monster-library/lantern-moth.json) has no settled
habitat. No new creature art is commissioned. The crab's level and suitability
for the proposed 75–105 range remain open. Roster acceptance, encounter tuning,
pursuit, rewards, audio implementation and the Lake exchange exit are pending.
The native export contains only the environment and terrain.

### Owner decision · 30 December 2026

The owner approved the five-screen environment and walk in
`old-waterline-walk.1` at commit `be0b559` without changes. The same assembly
is in `641c350` on the integration branch. This clears
the scene review for integration. The Lake exchange connection remains
open. Leave the room unpopulated until the routes and Monster Library
are complete. The optional Dewclaws in the review are a visual study only.

Defer sound production. Revisit the audio ideas above as a local arrangement
of the [Inland sea soundtrack](../../audio/music-guide.md#regional-soundtracks)
alongside the Lake exchange.

### Platform review · 02

The current [scene](../../art/scenes/old-waterline/README.md) adds 10 one-way
platforms to the original 3, for 13 across 5 screens. All are reachable
from both directions. The [route](../world-map/hunts.json) keeps a clear
path along the bank at y256. Climb the piers, cross the three timber stages and turn beneath the willow.

Open `old-waterline-walk.2` on the private desk. **Guided walk**
visits the raised paths on the way out and returns below. **Ledges**
shows the collision tops. The original scenery and animation remain in
place. The current [walk settings](walk.json) supersede earlier layout notes.

**Review question**  Can you tell the two shoals apart by their jumps?
