# Where to hunt

## Review record

**Owner approved overlapping ranges for ordinary hunts on 29 December 2026.**
The owner chose the wide view of `frontier-levels.1`, tab `wide-10-all`.
Reproduce the original comparison from `5c8e5c3` with the [atlas export](README.md#where-to-hunt).
The reviewed HTML has SHA-256
`2c8feb2c17064eae638c308a00dc67b2a1fd81b15d82572a266ae24c017bda5a`.
The original numbers and encounters remain proposals. Keep the
[regional loops](journeys.md#review-record), the [two forest crossings](../waterfall-forest/brief.md#two-independent-crossings)
and all 15 landscapes.

**Example at level 10.** A new adventurer can practise a
job in the reeds, try the forest or seek out the kelp ferry. A party on
one bank gives the player a reason to remember another. In the narrow study,
the next ordinary forest hunt comes at 11. The player gets a clearer signal
to move on, though a missed boat can leave them training in the delta.

## The road to 200

**Decided.** The [full-game level cap is 200](../../design/progression.md#full-game-level-cap).
**Decided on 29 December 2026.** Players can advance to 200 and keep
playing there without going back to earlier regions, with one exception
added on 31 December 2026. Job advancement at 30 and 70 takes place in
the [same family home](../settlements/brief.md#where-a-job-takes-you). Players can still
revisit a favourite hunt, help friends or take another path through the
forest. The owner expects roughly 10–20% of players to reach the cap.
We have no measured completion rate or target XP curve yet.

This supersedes the return expeditions in `frontier-200.1`, tab
`wide-180-all`, exported from `9055416` with SHA-256
`60674569f140d2e0e93c7d1c60d670ed889902aa5a23953ed0e6494c47eb6b9e`.
Both earlier plans included a second trip to the ice basins. Keep a
single continuous range there in this study.

### Two mainland routes and an optional reef

**Owner approved the route structure on 29 December 2026.** Storm
headlands and Fog peninsulas are the two main routes to 200. Either
route supports the full climb and play at the cap. Reef shallows is
an optional third route. Exact levels, encounters and settlement links
remain open. The [ferry decision](#reef-ferry) follows this review.

Reproduce `frontier-200.2` from `c0c5430` with the [atlas export](README.md#where-to-hunt).
The reviewed tab was `wide-180-all` and the HTML has SHA-256
`a11c170651b2b8a9095a933b394069d7fe9392270e0008964bdc992f51d7f97a`.

**Proposal.** Begin the last stretches of the journey well before 200.
Give each coast local goals, a place to meet friends and enough nearby
supplies to keep hunting. Let a player finish a local story or earn a
prized item even if they stop levelling there. At 200, the same grounds
can support gear hunts, crafting and bosses.

Select [Storm](levels.html#north-180-all), [Fog](levels.html#east-180-all)
or [Reef](levels.html#south-180-all) to follow the numbered regions.
These are examples of continuous journeys through the regional loops.
Players can switch paths, explore early or skip a hunt. The endpoints
are recommendations. Nothing checks character level at a border.

| Journey | Approach at 120 | New territory | Last hunts |
| --- | --- | --- | --- |
| [Storm](levels.html#north-120-all) | Ochre canyons, along the dry aqueduct | Storm headlands from 130 | From 185, follow flocks along the storm wall between gusts. |
| [Fog](levels.html#east-120-all) | Inland sea, along the old moorings | Fog peninsulas from 140 | From 185, pick off single gliders over the harbour. |
| [Reef](levels.html#south-120-all) | Basalt shore, between steam plumes | Reef shallows from 150 by scheduled ferry | From 180, split a pair across the shelves and regroup at the far breaker. |

**Recommendation.** Prove Storm and Fog first. They give a running
hunter and a patient solo hunter different reasons to stay. Both reach
a settlement on the proposed walking network. For Reef, test a paired
hunt and a way to resupply without sending players back.

At [180 in the fog](levels.html#east-180-N11) the hunter can already
climb above the pilots’ mirrors. At 185 they can try the final hunt
while the previous one still suits them. At 200 they might join friends
for rare gear. No trip to the starting city sits between those outings.
Test the same journey through an advancement, a defeat, a full bag and
a crafting session. A compulsory trainer or material back west would
break the promise just as surely as a missing path.

The [atlas check](check_levels.py) traces every proposed settlement
link on both mainland routes, checks that no region repeats and verifies
overlap at each handoff. From level 8 through 200, at least two regions
with mainland bases offer ordinary hunts at each integer level. The
test excludes sheltered hunts and the two offshore regions from that
count. It cannot verify the last walk, local supplies or the XP pace.

### Reef ferry

**Owner chose A on 29 December 2026.** A scheduled ferry carries
travellers from the [Basalt shore to the Reef shallows](levels.html#south-150-all-roads)
on their first trip and later visits. Discover the departure dock and
use the countdown to catch the boat. There is no tidal path to find or
cross before boarding.

The dotted line links N14 and N15. It leaves dock placement open.
Town 16 is one possible stop on the walk to the coast. The reef stays
free of settlements. Keep the two proposed ferries in the
[settlement study](journeys.md#the-first-chart-and-the-first-boat)
separate. Test a missed departure during a short session before choosing
the timetable and fare.

### Pacing and the last level

Use [full-game growth](../../studio-direction.md#characters-and-jobs).
Start classless at 0. Choose a permanent job in Caelbridge at 10.
Advance in the family home at 30 and 70, then in the frontier at 120.
Keep the level 1 cap and tuning
of the [Caelbridge trial](../caelbridge-expedition/playtest.md) intact.

1. Test at 10, 30, 70, 120, 150, 180 and 199. Measure XP per minute on two
   suitable hunts, including travel, recovery and an occupied bank. Pick a
   target number of sessions for each stretch before setting the XP table.
   Check progress after a short outing as well as a sustained hunt.
2. Budget 80 skill points and 400 attribute points after 120 under the
   current grant rules. Check when a job runs out of useful upgrades.
   Try evolving familiar skills between advancements before adding another
   job tier. Exact skill costs, ranks and the handling of early points are open.
3. At 199, try the last level without a mandatory boss or completed
   collection. At 200, finish a hunt and choose the next outing without
   another level as the incentive. Try rare gear above the mirrors,
   materials on the storm ridge or a boss with friends. Keep exact drops,
   excess XP, death at cap and smaller milestones open.

## Ordinary hunts and risky crossings

- Each range suggests **hunter levels** for several ordinary grounds in
  the region. A beginner and a veteran can see the same creatures. Here the
  player grows while the local threats stay put. Anyone may try a crossing.
- **Threat** is an example enemy level at one visible hazard. Leave
  room to watch it, turn back or slip past. **Beyond** suggests a smaller
  hunt reached by taking that risk. No boss, secret or job is required.
  These examples stay fixed when the slider moves.
- Keep towns and Glasswater Landing safe. The ranges belong to hunts
  outside the settlements. The studio map reveals every region for review.
  Preserve [character discovery](../../design/exploration.md) in play.
  Keep undiscovered hunts and secret exits off the fresh chart.

The original narrow-band comparison remains in the reviewed revision.
These provisional ranges describe the [current study](levels.html#wide-200-all-chart).

| Landscape | Hunter levels | Threat | Beyond |
| --- | ---: | ---: | ---: |
| [Reed delta](levels.html#wide-0-N02) | 0–12 | 6 | 0–3 |
| [Barrier islands](levels.html#wide-6-N01) | 5–18 | 24 | 4–8 |
| [Waterfall forest](levels.html#wide-6-N08) | 8–24 | 32 | 6–12 |
| [Violet foothills](levels.html#wide-10-N09) | 10–42 | 54 | 8–14 |
| [Windward cape](levels.html#wide-12-N13) | 12–30 | 36 | 8–13 |
| [Glacial inlets](levels.html#wide-20-N03) | 16–32 | 38 | 11–18 |
| [Suspended uplands](levels.html#wide-30-N07) | 22–72 | 65 | 19–27 |
| [Southern riverwoods](levels.html#wide-50-N12) | 35–85 | 78 | 28–37 |
| [Ice basins](levels.html#wide-50-N04) | 42–85 | 90 | 32–45 |
| [Ochre canyons](levels.html#wide-70-N06) | 65–145 | 108 | 55–68 |
| [Inland sea](levels.html#wide-90-N10) | 75–155 | 106 | 65–78 |
| [Basalt shore](levels.html#wide-90-N14) | 80–165 | 118 | 69–85 |
| [Storm headlands](levels.html#wide-130-N05) | 130–200 | 165 | 121–135 |
| [Fog peninsulas](levels.html#wide-140-N11) | 140–200 | 172 | 130–143 |
| [Reef shallows](levels.html#wide-150-N15) | 150–200 | 186 | 141–155 |

## What changes in play

1. **First risk.** At 0, practise on Reedbank, watch the ram turn and
   look for bubbles in still water beyond the sluice. A new backwater
   would extend the current lookout. On a return visit, test whether the
   player chooses to face the same ram. Keep the independent pumping
   station playtest unchanged.
2. **Before a job.** At [6 in the forest](levels.html#wide-6-N08-roads),
   a hunter who risks the level 32 patrol can find prey suited to levels
   6–12 under the dry root. Try both approaches without sound. Can the
   player see the branch bend, wait in cover and turn back before contact?
   Test the cliff separately. Neither route should force a fight or a
   blind landing. This tests the [explorer fantasy](../../vision.md#player-fantasy).
3. **After a job choice.** At [30](levels.html#wide-30-all-chart), try
   moving between the glacial inlets, the cape, the violet foothills
   and the uplands. At [70](levels.html#wide-70-all-chart), compare ice,
   canyon, uplands and riverwoods. Give one hunt to a full party. Ask where a
   solo hunter goes, why, and how they would meet a friend afterwards.
4. **Late journey.** At [120](levels.html#wide-120-all-chart), choose a
   coast. Try reaching a satisfying local goal by 150 or 180. Ask what
   made the trip worthwhile and what the player would do next. Test the
   final levels separately with players who want the long climb.

## Original overlap review · levels 0–130

In the original study at `5c8e5c3`, for each integer level from 0 to 130, count each region with a matching
ordinary hunt once. Exclude sheltered hunts from this count. Then repeat
using only regions with a settlement reachable from Caelbridge on the
proposed land links. This removes the barrier islands and reef shallows.
It measures access to a base. The last walk still needs a traversal test.

| Levels with at least two matching regions | Narrow | Overlapping |
| --- | ---: | ---: |
| Across all 15 landscapes | 76 of 131 | 126 of 131 |
| With a mainland base | 60 of 131 | 123 of 131 |

With overlap, every sampled level from 8 onward has two mainland regions
or more. At 0–7 the delta still needs variety. Keep the broad bank and
orchard as separate rhythms. Do not rely on early access to the kelp ferry.
The counts give equal weight to every level. They cannot predict time
spent in a region or prove that any crossing feels fair.

Wider bands need distinct terrain, prey and combat rhythms across more
grounds per region. If everyone chooses the same hunt despite a crowd,
compare total travel, recovery, damage and XP over a short session before
adding places. If players cannot tell which way to progress, revisit the
landmarks at the next fork.

Use the [interactive records](levels.js) and [offline check](check_levels.py)
for new comparisons. Individual hunting grounds still need their own
[area briefs](../README.md#design-a-new-area), including audio direction.
This study commissions no assets or levels.
