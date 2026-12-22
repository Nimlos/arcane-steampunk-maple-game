# World map · new continent

For the next review, compare [three journeys](compare.html) and the
[research behind them](research.md). This earlier sketch remains a proposal.

**Studio draft 1 · 22 December 2026.** [Open the interactive map](map.html)
locally. Select a place to see its neighbours and copy a prompt for one
design session. The [place register](map.html#register) lives in that file.
The codes stay with the places when they get names.

## The journey to try

At Hollow Sluice, water falls and violet drops climb. Follow the drops
past the ram. On the other side, tiny creatures graze in the shelter of
the bank. A log drifts uphill carrying a fresh saw cut. **Who sent it up?**

Follow the logs to a town where people walk out onto floating bundles to
sort them. Climb beside the loaded lines to a second city and recognise
the same timber in the rafters of the station. Take the train home. On
the next trip, start at that station and head out under the freight lines.
Eventually even the cables run out.

This is one possible journey. Leave the cause of the rising drops and
the fate of the orchard open. Someone who never spoke to the steward
can still follow the river.

## Read the routes

The top row compresses the [eight playable maps](../caelbridge-expedition/README.md).
Every other place and every connection below that row is **proposed**.
Positions show connections, with no implied compass direction, distance or
level requirement. Each line works both ways. The double line is the ferry,
the dotted line a possible rail service after station discovery.

```text
 C01 ===== G00 ----- G01 ----- G02 ----- G03
  :                             |         |
  :                            G05       G04
  :                                       |
 C02 ----- I01 ----- I02 ----- T01 ----- R01
            |         |         |
           B01       F01       F02 ----- B02
                      |         |
                     F00 ----- F03
                      |
                     F04
```

| Part of the world | What the player can do | What holds it together |
| --- | --- | --- |
| Caelbridge and Glasswater | Leave friends at the fountain, hunt on foot, then risk the ram or try an orchard detour. | A ferry still brings drinking water to fruit growers surrounded by water. |
| River town and second city | Follow timber upriver and find a faster way home. Revisit from the city for a different hunt. | Raft crews depend on the rising current. Mill crews want a steady supply even when it runs weak. |
| Edge of the survey | Reach the last outpost by following machinery from the mills or wildlife from the river. Compare the two ways back. | A line of survey poles stops. Maintained paths continue beyond it. Leave who maintains them open. |

**Boss places.** G05 is a side hunt with a field boss. B01 is a private
fight off the mill route. B02 is a local story encounter. F04 is a
candidate for an announced world boss confined to that ground. All four
are optional dead ends. The river ram stays an ordinary tough animal.
A party heading to town never has to wait on a boss spawn.

**Scope.** The [studio direction](../../studio-direction.md) sets the
gateway, developed centres, trade routes and thinning infrastructure.
Aetherfall remains unplaced. Keep the old continent off this trip and
leave room beyond F04. The [pumping station](../../glasswater-expedition.md)
remains a separate test. Leave the final map count, job headquarters,
level bands, fares and rewards open.

Show players only what their character can know. Follow the
[Commission chart](../../design/movement-and-world-navigation.md#map-exits-and-orientation)
and [Journal](../../design/exploration.md). Established cities and known
transport corridors can appear before use. Reveal hunts, links and secrets
through discovery. Keep the [three map scales](../../ui/behaviour.md#world-map)
and shared travel routes independent of local story progress.

## Start one area

> $creative-director Explore G04 from docs/production/world-map/brief.md.
> Read its row and neighbours in map.html. Start or resume the shared
> area brief and bring in $audio-director. Show me the first view from
> the far side of the ram. Keep the route provisional and stop at concept review.

One fresh session per place. Search for an existing brief first. For a new
slot use `docs/production/<lowercase-id>/brief.md` and link it from the
register when started. Follow [Design a new area](../README.md#design-a-new-area).
Keep open choices and owner decisions separate. For a proposed connection,
check the return trip with the neighbouring brief before either side commits
to an exit. Edit the register once per link and keep the sketch in sync.
The owner commissions work separately.

## Audio

Proposal for the regional transitions. Keep the [released loops and effects](../../audio/playback.md)
in place. Walk these boundaries both ways with the Audio Director in each
area brief before planning individual sounds.

| Walk | Music and surroundings | Actions and surfaces |
| --- | --- | --- |
| Sluice to river | Let the falling water recede until the soft knocks of drifting timber stand out. Bring in a high, sparse current over long gaps in the brass. On return the roar warns of the crossing. | Reuse firm ground at the arch and grass on the far bank. Hear the jump leave one and land on the other. Keep impacts and player damage above the water. |
| River to mills | Let distant cable strain precede the first sight of the lift. The town's short brass calls stretch into long answers at the city. Reverse the balance going downriver. | A passing load pulls the rope taut. Try a hollow wood landing on the raft, then the existing brass ring on a gangway. Wood needs a listening test. Keep departure signals clear. |
| Mills or river to outpost | Let the last pulley or the last wash of water fall away. Give both arrivals the same quiet horn reply. On departure, the first returning sound identifies the way back. | Wind catches a survey pennant. Reuse grass and firm ground. Lower sustained wind under attack warnings. Keep a boss call inside its own ground. |

On a second trip, vary the timber contacts and leave gaps in the wind.
Skip repeated arrival flourishes. With eyes closed, can a listener tell
which way leads back to the mills and distinguish a landed hit from damage?

## First test

Try [G03 to G04](map.html#G04) before building a town. The [current route](../../../data/routes/caelbridge/sluice.json)
ends at the lookout arch. Give the proposed onward path room beside the
[contract wheel](../caelbridge-expedition/against-the-flow-v1.md) so using
one never triggers the other. Watch one explorer turn back to train and
another slip past the living ram. Can the second hunt comfortably beyond
it, point out where the logs are going and get home with the contract
untouched? Test the far bank even if the larger route changes.
