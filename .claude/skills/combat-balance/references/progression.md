# Progression, rewards and the economy

Use the section relevant to the choice. A fast clear can bring forward a
level, which makes the next clear faster and can change which route pays.
Trace that loop before adjusting XP, cost or supply.

## How long until the next useful choice?

1. Pick a milestone a player can recognise, such as a new skill, a viable
   crossing, a usable item or a craft. Separate first visits, repeat visits
   and play at the cap. Count what the player can keep at a session boundary.
2. If `X(L)` is **cumulative** XP to reach level L, the next level costs
   `X(L+1) − X(L)`. For a fixed reward use `ceil(remaining XP / credited XP)`
   kills. For a route, use actual grants, rounding, overflow, one-time
   rewards, death losses and pauses. A level-up can change the next kill.
3. Compare net progress per **elapsed** minute with progress per fighting
   minute. Include travel, queues, waiting for spawns, competition, menus,
   looting, consumables, retries and the journey back. Avoid charging two
   overlapping activities twice. For variable routes report the fraction
   finishing within budget and the time distribution, including unfinished
   outings. Recompute the rate after each significant unlock.
4. To draft a curve, work backwards from a proposed time to each milestone
   and a measured net earning rate. Multiply time by rate for an initial XP
   cost. Round to attainable grants, replay, then inspect neighbouring levels
   for sudden extra trips, long stretches with no choice and obsolete gear
   earned too late. Label all unapproved times as trial values.

**Illustration, invented routes.** Route A awards 120 XP per fighting
minute after 8 minutes of travel. B awards 80 after 1 minute. With no other
costs, a 10-minute outing earns 240 versus 720. At 30 minutes it earns
2,640 versus 2,320. The crossover is 22 minutes. Test realistic whole pulls,
the return trip, saving in place and the time to the first useful reward
before reducing A's rate. A ranking can reverse with session length.

### Boundaries in Arcane Steampunk

- [Current expedition](../../../../internal/sim/progress.go). From zero,
  three ordinary kills at 10 XP reach 30. A tough kill for 25 followed by
  an ordinary one credits only 5 on that last kill. Check `Earned` on the
  tick. Later kills award zero XP. One skill point and five attribute points
  arrive once. Use `make reedbank` to play the choice. A level 1 combat study
  already at the cap gives no evidence about levelling speed.
- [Full-game progression](../../../../docs/design/progression.md). From
  level 0 to 200 there are 200 grants, currently 200 skill and 1,000
  attribute points before starting values. Include levels 1–10. Treatment of
  early points before the permanent job choice at 10 is open. The proposed
  later milestones are test cases. Cross 199 → 200 with surplus, earn more,
  save and reload. Check the last grant occurs once. Keep excess XP and
  death at cap as explicit open questions.
- Total the unlock and rank costs of **one legal path** at every gate.
  Include prerequisites, exclusive alternatives, banked points, replacements
  and refunds. Count when the player can use a skill, including available
  slots and gear. Check an early mistake, a viable low-investment choice and
  an optimised build. Preserve the opportunity to finish the job's skills.
  Recheck existing characters after changes and the optional free resets at
  advancements and after major changes affecting a build.
- [Hunting ranges](../../../../docs/production/world-map/levels.md#two-mainland-routes-and-an-optional-reef).
  Test Storm headlands and Fog peninsulas independently to **and at** 200.
  Audit traversal, services, upgrades and materials as well as kills. Keep
  Reef shallows, earlier return trips and collections optional. A form has
  [one level everywhere](../../../../docs/design/monsters.md). Check rank,
  rarity and distribution separately. Keep the owner's estimate of who
  reaches cap separate from any target time or measured completion rate.

## Who gets the reward?

Apply [sharing rules](../../../../docs/studio-direction.md#sharing-the-world)
before calculating individual pace. Log eligible attempts and credited
awards alongside group kills.

- Ordinary first hit claims for the player or party. Divide bonus-adjusted XP
  equally and currency equally. Check integer remainders. Compare each
  player's rate to solo at the same investment. For equal encounters and
  `n` eligible players with total XP multiplier `b`, a party needs `n/b`
  times the solo kill rate to tie solo XP per member, before rounding.
- Gear and materials go to a random eligible member. With one independent
  roll of chance `p` and uniform choice among a stable `n`, a specific
  player's chance is `p/n`. Recalculate for changing eligibility or a shared
  crafting pool. Public events reward eligible contributors individually.
  Include healing, protection and objectives. Check repeat reward limits,
  joining late, a support build and a nonparticipant.
- Count time to recover and retry after death. Where full-game XP penalties
  apply, model loss from **current-level progress** and beginner relief.
  Instanced bosses waive XP loss. Keep the playtest's actual rules separate.

## How long can a reasonable player go empty-handed?

For the [first-success calculator](../scripts/reward.py), give fractions
**conditional on every prior attempt failing**. The last chance repeats.
Count eligible attempts available within **both** time and resource budgets,
including the successful attempt. Use the smaller of the two whole counts.

```sh
python3 .claude/skills/combat-balance/scripts/reward.py .05 --tries 20 --minutes 2
python3 .claude/skills/combat-balance/scripts/reward.py .20 .30 .40 --tries 5 --cost 3 --minutes 4
```

| Example, illustrative only | Mean attempts | P50 | P90 | P95 | Still empty at budget |
|---|---:|---:|---:|---:|---:|
| 5% each time, 20 tries | 20 | 14 | 45 | 59 | 35.85% |
| 20%, 30%, then 40%, 5 tries | 3.2 | 3 | 6 | 7 | 12.096% |

P90 is the first whole attempt count by which at least 90% succeed.
In the second example, 15 inputs and 20 minutes fund five tries. Stopping
at success or five attempts costs 8.6928 inputs on average. Continuing
until success costs 9.6 on average. Six attempts, enough for P90, require
18 inputs and 24 minutes. Check a proposed fix against both constraints
and its effect on supply.

For independent constant chance `p`, the chance of no success after `n`
tries is `S(n) = (1−p)^n` and mean tries is `1/p`. With changing chances
start at `S(0) = 1` and multiply by `1−p_i` after each attempt `i`. Mean
tries is the sum of `S(n)` from zero onward. For a budget of `k` tries
sum only `S(0)` through `S(k−1)` for expected tries paid. Multiply each
term by that attempt's cost for varying deterministic costs.

For a proposed coverage `q` within `k > 0` independent fixed-chance tries,
the minimum per-try probability is `1 − (1−q)^(1/k)`. Getting 90% coverage
in five tries takes about 36.9043% per try. Round **up** to the next
supported value and check one step below. For increasing odds, vary one
part of the sequence and recompute the product. If even the maximum chance
on every roll misses the goal, the budget or the goal must change to keep
that cap. Also check how often the rare item now enters circulation.

Use a state model or simulation for multiple drops, duplicate protection,
prerequisite crafts, odds resetting between sessions, random attempt lengths
or correlated supply. Track possessions and persistent failure counts across
sessions. Rerun across independent seeds and compare a simple case to the
calculator. Do not multiply marginal chances unless independence holds.

[Equipment direction](../../../../docs/studio-direction.md#economy-and-time)
gives early success and better odds after later failures up to a cap below
certainty. Consume inputs on failure and preserve gear and previous upgrades.
Avoid guaranteed late success. Luck affects combat only. Check whether a
player can progress without the rare result or a recurring chore.

## What changes elsewhere in the economy?

Draw one path from source to use. Keep separate ledgers for each item and
currency, for a player and for the world. Start with a short outing, then
repeat to expose accumulation and shortages.

| Event | Personal check | World check |
|---|---|---|
| Hunt, gather, salvage | Yield after eligibility, travel and inventory limits | Items created, gear removed, ordinary vs contested node refresh |
| Craft or enhance | Scarcest input, competing recipes, failure cost, useful output | Inputs consumed, outputs created, recycled materials |
| Trade or bank | Price paid or received after fees, time to sell, accessibility | Transfers cancel across holders, fees remove currency |
| Upgrade or respec | Time to afford it, alternatives forgone, recovery after a mistake | Demand by build and level, permanent changes in recurring costs |

Reconcile closing stock = opening stock + creation − destruction + net
transfers. An NPC purchase can create currency. A sale between players moves
currency. Track quantities, actual sale prices, transaction volume and time
to sell separately. A rising price alone does not identify a shortage.

Check the cheapest repeatable loop. If crafting consumes four ingots and
salvaging its output returns five with no other cost, each cycle creates
one ingot. Include real fees, time, limits and sell-through before calling a
profitable craft exploitable. Also look for the reverse problem, such as
requiring an advanced tool to obtain the only ingredient for that tool.
Compare fresh and wealthy characters, self-supply and trade, quiet and busy
markets. Verify a material sink still leaves a path for newcomers.

Use [systems design](../../../../.agents/skills/systems-designer/SKILL.md)
for new rules and [economy design](../../../../.agents/skills/economy-designer/SKILL.md)
for detailed market design. See the [research guide](../../../../docs/production/game-balance.md)
for selecting comparisons and deciding when evidence warrants a change.

After changing the calculator, run
`python3 -B -m unittest discover -s .claude/skills/combat-balance/scripts`.
