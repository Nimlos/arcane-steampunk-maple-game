# From design to playable review

Pick the smallest comparison that could change the recommendation. On
paper, describe what to build and what would disprove it. When a relevant
build exists, inspect it and run the applicable checks. Name the build,
room, loadout, gear, input method and any assumptions that affect the
answer. A script can verify a rule. Enjoyment, readability and fatigue
still need a player.

## Before the first review

- Can we describe a moment that makes a player choose this job over the
  nearest alternative? Try the identical obstacle with both. Include the
  moment a familiar tactic fails and a recovery that fits the job.
- Can a new player succeed on an ordinary pack before earning the full
  kit? Can a practised player change the outcome by watching something in
  the world? Remove the favourite combination and check the fallback.
- Do the opening kit, two intermediate purchase orders and full kit fit
  the brief? Can the player point to what changes at the next advancement?
- Do the concept pose, sound and action all communicate the same cause
  and effect? Identify a reusable asset, a genuinely new requirement and
  the riskiest unanswered question before production.

## When a prototype is requested

Use [one shared brief](questions.md#what-goes-to-the-team) with the
encounter, input sequence and expected result. Include current reference
revisions and the parts still open.
Organise independent work according to the [studio workflow](../../../../AGENTS.md#one-deliverable-per-agent-session).
Keep an isolated trial separate from expedition saves and shared tuning.

- Involve the Art and Audio Directors at concept stage. Give them one
  action from source to finish, its hit and miss, the nearby threat and
  the repeated hunting rhythm. Review a representative concept before
  commissioning assets. Use the [art guide](../../../../docs/art/style-guide.md),
  [combat animation](../../../../docs/art/animation-guide.md#combat-and-reactions)
  and [sound guide](../../../../docs/audio/README.md#shape-the-sound).
- Prototype the defining decision first. Give gameplay the inputs, price,
  timing, targets, legal follow-ups and exit conditions from
  [combat design](../../combat-design/SKILL.md). Try it on moving enemies.
  Preserve the part that works when adding the rest of the kit.
- Use [combat balance](../../combat-balance/SKILL.md) for numerical
  alternatives, including the cost to the player. Keep one matched input
  replay, then allow the hunter to adapt to the changed result. Check an
  easier tactic and a different route before recommending a buff.

## Reusable encounters

These are test setups. Use existing rooms where possible. Record gaps
honestly when a boss, second player, physical pad or later rank is absent.

| Setup | Change one thing | Watch and respond |
|---|---|---|
| First encounter | One easy enemy, then a moving pair. Give a demonstration only if needed. Reverse the approach. | Observe first success, first voluntary repeat and deliberate adjustment separately. If only the demonstration works, inspect the cue. |
| Pack | Spread out the same creatures or change their arrival order. Repeat with one outside the area. | Check target selection, pursuit of surviving victims, unwanted hits, crowd control and duplicate rewards. Test another spacing before adding reach. |
| Crossing | Run, turn, jump, aim above and below, then try occupied and blocked destinations. | Check legal risk, safe retreat, a daring crossing and a stronger return. Inspect cancels and the first legal follow-up. |
| Incoming blow | Try an early, on-time and late defence while a skill is active. Add a second or rear threat. | Check the cost of abandoning the attack, protection, shield refresh, and which warning remains readable. |
| Tough enemy and boss | Survive the opening burst. Move during the next one. Try a target that cannot be pulled. | Check useful actions between cooldowns, movement commitment, mana for defence and an alternative when control fails. |
| Shared fight | Remove the ally, add them, then duplicate the job. | Verify an optional contribution, clear ownership, no endless control and visible threats through overlapping effects. |
| Sustained hunt | Compare core-only, deliberate combinations and the simplest shortcut over the same route. Try a different pace and a second density. | Count clears, deaths, missed opportunities, MP denials and waits. Separate idle respawn time from recovery. Ask what the player would repeat. |
| Mentor trial | Lend equal gear and comparable ranks. Alternate paths on the same obstacle. Hide damage totals, then show them. | Check whether a player can explain the sacrifice. Try cancel, preview, confirm, reset and reload when supported. |

For a full playable pass, repeat the most revealing sequence on keyboard
and pad. Check held controls, rapid repetition, modifier changes, returning
to basic actions and a lower-effort alternative. Verify pause, device loss,
defeat and retry clear or preserve state as intended. At 640 × 360 watch
muted and with reduced personal effects. Listen again during a busy fight
on the target playback path. Compare the first use with a ten-minute hunt.

## Worked review of the Machinist

**Recommendation.** Keep both ways to spend the wheel in the Reedbank
prototype. The player can take its place to escape or consume it to
attack from safety. A grenade and ranged Snap already give a good reason
to stay nearby. The question is whether the next threat makes leaving
early valuable.

**What we know.** In trial `0e4dc8f`, the opening kit is Snap Shut,
Trade Places and Gravity Grenade. The full kit adds Grand Assembly,
Copper Dividend and Bubble Glass. The ranged bite earns one refund on a
hit, even against two. Guarding gives up that bite. A successful block
triggers the shield. Those are two different rewards for the same flight.
The [recorded hunts](../../../../docs/production/game-balance.md#machinist-hunting-trial)
show how strongly double catches depend on patrol spacing and input pace.
The hunt script does not use guard. Test that passive separately.

**Try it in a checkout with the prototype.** Run `go run ./spikes/snap-shut`.
Select **9** with the full kit. Wait about two seconds, walk right for a
second and lob **I**. Take a short step, tap **I** as the petals open,
then try two **L** presses. Retry with **R**. After the same pull, throw
**K**, walk away and hold **U** as the wheel lands. Try leaving just as
early with the claw. See the [matched movement test](../../../../docs/production/job-design.md#when-does-the-crab-earn-the-wheel).

Use **4**, then **E**, for an escape with a clear landing and an incoming
blow. Swapping onto the gathered pack in Trio tests contact danger instead.
**7** and **8** isolate the passives. For a scripted baseline, run
`go test -count=1 -v -run TestHuntPacing ./spikes/snap-shut/trial`.

**Next decision.** Watch a fresh pack without prescribing the sequence.
Ask *What made you use the wheel there?* If the player never sees a reason
to spend it on the crab, try a reason to leave early before changing damage.
If the player intends to summon but swaps by mistake, test the controls
and landing cue first. Report what actually happened separately from these
predictions.

### Recover the trial from local history

If the checkout lacks the prototype and the revision is available, this
exports a standalone copy without switching branches. Run from the
repository root. The temporary copy builds silently without the private
recordings. Use it for mechanics, never to judge the mix.

```sh
trial=$(mktemp -d) &&
git archive 0e4dc8f -- go.mod go.sum data docs/art internal spikes/snap-shut > "$trial/source.tar" &&
tar -xf "$trial/source.tar" -C "$trial" &&
(cd "$trial" && go test -count=1 -v -run TestHuntPacing ./spikes/snap-shut/trial)
```

In the same shell on a machine with a display, use
`(cd "$trial" && go run -buildvcs=false ./spikes/snap-shut)`.
If the revision is absent, use the recorded study and flag the missing
playable build when reporting readiness.
