# Combat checks

Start with the closest playable case. For a new kit, use the same questions
with its own input, timing and damage code. Keep the build ID with any numbers.

## Run the level 1 comparison

From the repository root, run the [study probe](../scripts/moves.go).

```sh
go run -tags combatstudy ./.claude/skills/combat-balance/scripts
go run -tags combatstudy ./.claude/skills/combat-balance/scripts -strength 5
go run -tags combatstudy ./.claude/skills/combat-balance/scripts -every 21
```

For an isolated change, supply a **complete** copy of
[the tuning](../../../../data/tuning.json). This example changes ordinary HP
only. Check the baseline still matches before applying the example.

```sh
trial=$(mktemp -d)
python3 - "$trial/hp.json" <<'PY'
import json, sys
from pathlib import Path
data = json.loads(Path("data/tuning.json").read_text())
assert data["monsters"]["ordinary"]["hp"] == 30
data["monsters"]["ordinary"]["hp"] = 31
Path(sys.argv[1]).write_text(json.dumps(data))
PY
go run -tags combatstudy ./.claude/skills/combat-balance/scripts -compare "$trial/hp.json"
go run -tags combatstudy ./.claude/skills/combat-balance/scripts -ring -compare "$trial/hp.json"
```

The first table assumes enough mana, constant hits and immediate reuse.
The second sends fresh taps at ticks 0, 24, 48, … to the real
[combat study](../../../../spikes/02-combat/round.go). Each row starts fresh.
Change the interval with `-every` and spend 0–5 points with `-strength`.
Use `-ring` to apply the [loaned Gauge Ring](../../../../internal/inventory/inventory.go)
from the expedition to both versions. The study normally starts unequipped.
“Then basic” uses the skill once and follows up with free attacks.
“MP paid to KO” counts gross spending through the first kill, before
subtracting any mana regained. A dash means the event never happened.

Duel has one tough opponent. Lineup has four ordinary enemies, one beyond
the first sweep. Patrols wait until struck. Chase, separation, knockback and
contact still run. The hunter stands still and keeps tapping even at empty
space. Stop at a clear, player reset, imminent enemy respawn or three seconds.
A timeout is an incomplete attempt. Compare equal windows or time to the same
event. MP left at an early clear and MP left after a timeout cover different
durations. This probe cannot establish sustained hunting pace.

**Worked check at revision `801b15f`.** At zero Strength, one extra ordinary
HP changes both exposure and the value of the moves. Results below use
24-tick taps. Time is measured from the first press, with tick zero included
as the origin.

| Lineup move | Targets on first impact | First kill tick, 30 → 31 HP | Contacts taken, 30 → 31 HP |
|---|---:|---:|---:|
| Basic | 1 | 56 → 80 | 0 → 1 |
| Heavy Strike | 1 | 32 → 32 | 0 → 0 |
| Heavy once, then basic | 1 | 32 → 56 | 0 → 0 |
| Sweep | 3 | 56 → 80 | 0 → 1 |

Heavy followed by basic at **30 HP** kills as quickly as two Heavy Strikes,
for 8 MP instead of 16. At **31 HP** the cheaper sequence needs another
hit. Equipping the loan ring restores the two-hit kill. The fifth Strength
point alone takes basic and Sweep from 14 to 15 damage, saving a hit against
30 HP but leaving 1 HP after two hits against 31. If the concern is empty
ground, test another patrol arrangement before changing health.

To try the timing by hand, run `make combat-study`. Use **1 / 2** for
Heavy / Palm Wave (`sweep`), **C** for the room, **R** to reset, **L** to
tap the skill, **J** to repeat basic, **P** and **.** to step. **B** changes
the drawing. **3** is the study's disc. See the [pad controls and Free
hunt](../../../../spikes/02-combat/README.md#controls). Use the expedition
to verify any claim about progression or normal equipment.

## Count the events that decide the fight

- Read [simulation order](../../../../internal/sim/sim.go),
  [swing resolution](../../../../internal/sim/attack.go) and
  [skill readiness](../../../../internal/sim/skill.go). At 60 ticks/s, count
  from accepted input. Record the acquisition delay separately. With fixed
  positive damage `d` and HP `h`, hits = `ceil(h/d)`. Earliest lethal tick =
  `first impact + (hits − 1) × start-to-start interval`. Divide ticks by 60
  for elapsed seconds. Recovery here is measured from swing start. Adding
  impact time every cycle would count startup twice.
- With current defaults, basic can connect on ticks 8–11. The two skills
  check tick 8. A hit allows the next start on tick 24, a miss on 21.
  Try the last early tick and the first legal tick. In Duel, Heavy tapped
  every 21 ticks has three early rejections and kills on tick 134. Tapping
  every 24 lands the kill on tick 80. Check fresh presses, holds and releases.
  Input buffering, animation, cooldown, hit recovery and MP can each explain
  a refused action. Identify which one gated it.
- Movement precedes resolution. Test edge contact, one step inside, a wall,
  a lower platform, apex and landing. A swing needs unobstructed overlap
  with positive area. A hit can stagger or kill before contact that tick.
  Count `Swing.Hits` on `AttackImpact` once and `KilledAll` on that step.
  Record useful damage as `min(damage, remaining HP)` per victim, excess
  separately. Check target caps, repeat hits on the same actor and attacks
  still travelling when the next one starts.
- Measure both the opener and a repeatable cycle including setup, misses,
  movement, recovery and unavailable targets. For a short boss window count
  actual impacts before it closes. For a longer hunt divide total useful
  damage by total elapsed time. Log casts started and resolved separately.
  A summon can keep hitting while the player attacks. Count both on one
  timeline and attribute each hit once.

## Choose a first value for a new move

Start from the decision, then work backwards. These are bounds under stated
assumptions. Confirm the result with a real encounter.

- **Damage.** For exactly `n ≥ 2` identical integer hits to kill an enemy
  with `h` HP, the final damage per hit has to be in
  `[ceil(h/n), floor((h−1)/(n−1))]`. For a one-hit kill the minimum is
  `h`. Against 30 HP, exactly three hits allow 10–14 damage. A flat +5
  bonus necessarily crosses that boundary. Decide whether this is the
  payoff for specialising. If three hits must hold at both gear levels,
  changing base damage alone cannot do it.
- **Timing.** To fit `n` impacts by the last vulnerable tick `w`, require
  `first impact + (n−1) × interval ≤ w` for constant timing. For example,
  impacts at 8 and 32 both count if the window closes after tick 32.
  Try arriving a step late. Check cooldown start, projectile travel, hit
  pauses, cancels and the last safe moment to defend before shortening it.
- **Resource cost.** For an indefinitely repeating pattern, total spend
  cannot exceed the recovery actually collected plus valid refunds over
  a cycle. With uninterrupted recovery at 4 MP/s, 8 MP buys one Heavy
  every two seconds on average. Faster bursts use reserves. Put free
  attacks and travel into that same cycle, then check whether the next
  defensive action is still affordable when the warning appears.

## Check the cost of the advantage

**Mana.** The current core skills have recovery and no separate cooldown.
Mana recovers before spending, one per 15 ticks below 80, with no credit
stored at full. A cast pays once on start, even on a miss or a multi-hit
sweep. Heavy at full hit cadence spends 20 MP/s, Sweep 15, with at most
4 MP/s recovered. A full bar masks this difference. Test until the pattern
repeats or the shortfall is visible. Track time to first otherwise legal
denial, opportunities lost, free attacks, potion use and MP before each pull.
Compare deliberate mixed play with constant casting. An empty bar with no
missed opportunity can be a good spend.

**Builds.** Use [the game's calculation](../../../../internal/sim/build.go).
Apply worn gear minus that mode's reference once. Count a two-handed item
once. Current Strength adds 1 per hit and Vitality adds 5 maximum HP without
healing. Other attributes record investment only here. For a proposed system
write down flat changes, additive groups, multipliers, defence, floors,
rounding, caps and proc order as executed. Test zero investment, a plausible
split and a specialised build. For chance effects compare lethal probability
by a deadline and a bad sequence. Dividing HP by average damage can miss
a whole extra swing.

**Survival and utility.** For identical uninterrupted hits of damage `d`,
`ceil(current HP/d)` is the lethal hit. Test real
[contact](../../../../internal/sim/contact.go), protection, recovery and
knockback before converting that to time. Replay a situation with and
without a guard, heal, stun, pull or escape. Measure actual damage prevented,
successful crossings, allies saved or actions recovered. Exclude overheal,
overlapping control time and damage another defence already prevented.
Check whether an enemy ever gets to act. Test repeated control with two
players if the mode supports it.

**Combinations.** Compare A alone, B alone, A then B and the best ordinary
use of the same slots, mana and time. Try reversed order and a failed setup.
For the wheel, price the escape given up by spending it on an attack. Check
whether throwing from a jump or swapping onto a moving target changes the
opportunity. Watch for charge refunds on every victim, recursive triggers,
cooldowns that start before a summon ends and permanent protection.

## Compare jobs in places people actually play

| Situation | What to measure | What could explain the result |
|---|---|---|
| One tough enemy, then a cluster | First kill, last kill, contact hits, MP per pull | Grouping time, cleave coverage, survivors chasing |
| Sparse platforms, then a busy route | Time seeking a target, moving, fighting, recovering and waiting | Patrol overlap, competition, vertical reach, respawns |
| Risky crossing, retreat and stronger return | Success, threat exposure, safe escape opportunities | Movement options, gear thresholds, checkpoints |
| Elite or boss, then repeat with a party | Windows used, avoidable hits, revives, failed mechanics and completion | Telegraph time, defensive answers, support, revives or forced roles |

Match attainable gear, point budget, available slots, route knowledge and
practice time. Compare an easy pad sequence with a practised rotation. Check
swaps, chords, holds and presses per minute. Test one poor input and one
missed warning. Every job needs a response to danger. It can have a different
best situation. If one strategy wins on performance, safety, ease and cost
in every common situation, look for a missing tradeoff. If a specialist
wins only in rare situations, check how often those situations actually occur.
Keep results by context before weighting them by observed play.

For longer runs see the [Machinist comparison](../../../../docs/production/game-balance.md#machinist-hunting-trial)
and follow faster kills into [progression and rewards](progression.md).

When updating the probe or its study fixtures, run
`go test -count=1 -tags combatstudy ./.claude/skills/combat-balance/scripts ./spikes/02-combat`
explicitly. The default Go package scan skips the hidden skill directory.
