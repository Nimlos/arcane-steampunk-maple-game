# A Clean Cut

**First expedition contract · proposal 1 · 20 December 2026**

For owner review against the [eight-area playtest](playtest.md) at
`2aedf6e`. The story, lines, controls and rules below are proposals for
one solo run. No change to canon, system decisions or production approvals.

**The question to test** is whether a player who came to hunt will turn
back to tell someone what they found, even with the orchard in sight.

A bellfruit basket reaches Caelbridge with its carrying strap cut clean
through. The pickers blame the Dewclaws. After a short hunt, the player
can explain the strap. The pier steward has saved a piece of fruit from
the same basket. Something with teeth got to it first.

## The first walk

| Place and existing anchor | What the player can do | What changes |
| --- | --- | --- |
| Central Station · conductor x272 | Ask for directions or walk past. | Learn how to talk and where the Commission desk is. No prerequisite. |
| Founders’ Plaza · clerk x448 | Hear the request. Choose **Take contract** or **Maybe later**. | Accepting signs the traveller onto this job. The clerk points to the koi pennant. |
| Terminal and cabin | Board, wander, disembark. | The existing crossing plays uninterrupted. No timed conversation. |
| Glasswater Landing · pier steward x208 | Ask about the basket on arrival or go straight to the trail. | The steward shows what to look for. The same person receives the report. |
| Reedbank Trail | Defeat **one Dewclaw** anywhere on the trail while the contract is active. | The tracked objective changes to **Report at Glasswater Landing**. The player can stay, train or continue east. |
| Glasswater Landing · pier steward x208 | Choose **Give report** or **Later**. | Reporting completes the job once. The steward changes the next shipment and offers an orchard lead. |
| Return visits | Speak to the steward or clerk again. | Both remember the report. The clue remains available. No repeat payout. |

**Why one?** A single fight answers the question about the pincers. At
the current tuning it earns 10 XP. A player who stays for two more defeats
reaches the existing 30 XP skill choice. Requiring three would guarantee
a skill opportunity on a fresh run, but would also make the story wait
for the training goal. Start with one and watch who stays voluntarily.

**Why report on the pier?** The steward can act on the information and
give the player a reason to return to the orchard. A plaza hand-in would
require another ferry ride before the player learns what happened. Leave
the clerk's acknowledgement as an optional payoff on the next city visit.

## Lines to try aloud

**Conductor**
“First day? Through the arch, past the fountain. The Commission clerk
has a job for anyone who can get a basket home in one piece.”

**Commission clerk**
“See this strap? One clean cut. The pickers blame the Dewclaws.”
“Take the koi ferry. Hunt one on Reedbank Trail and tell the pier
steward if those pincers could do this.”

**Pier steward, before the hunt**
“I’ve been tying those handles for twenty years. If it’s my knot,
you can tell me. Just tell me quietly.”

**Pier steward, when ready**
“Well? Was it the knot?”

**Traveller · Give report**
“Your knot held. A Dewclaw could snip that strap in one go.”

**Pier steward, after reporting**
“Brass sleeves for the straps, then. Now look at this bellfruit.
See the two little grooves?”
“Those are teeth. And that purple fork runs right through the rind.
If you go east past the willow, look for that mark.”

**Clerk, on a later visit**
“First basket with the brass sleeves came in this morning. Both handles
still on. The steward asked me to thank you.”

The proposed payoff is a completed Journal entry,
changed greetings and an optional lead. The hunt pays normal XP. No extra
currency, fruit item, skill, rank or reputation grant in this test.

## What the player sees

- Give each speaker a small speech symbol. At the desk and the ready
  steward add a short action label so colour is never the only cue.
  Try a grounded range of 24 px each way on the same floor. Keep the
  marker on the clerk behind the counter, clear of the two customers.
- Try **J / X** for Talk in these three safe locations, where attacks
  are already suppressed. **Up** stays travel. Use the existing confirm
  and cancel actions for choices. A fresh press opens one exchange.
  Release before advancing. **Maybe later** and **Later** are safe exits.
- Keep the speaker and traveller visible at 640 × 360. Show the role,
  one or two short lines and at most two choices. Let the player read
  at their own pace. Pause the solo simulation during dialogue. Menu,
  reconnect and skill choice take priority. Closing a panel must never
  swing, jump, board, accept or submit a second time.
- Use the existing Quest Journal. Available shows the title, clerk and
  plaza once Caelbridge is known. Show the request in person. Active
  shows the current objective and reward. When tracked, show a compact
  numbered cue in the existing HUD strip. Preserve health, combat and
  discovery prompts. The full-game HUD and map are separate work.
- Show a report-ready job under Active. Completed summarises the result.
  Untracking or replacing a slot keeps progress. Abandon defaults to
  **Keep quest** and explains the reset and restart at the clerk.

## State and exceptions

| Event | Proposed rule |
| --- | --- |
| Skip the conductor or decline | Keep the desk available. All eight maps and all fights still work. |
| Hunt before accepting, or start directly at a hunt | Keep XP, discoveries and visits. Require a fresh defeat after acceptance. Acknowledge prior travel in the clerk’s greeting. |
| Defeat a Dewclaw after accepting | Count once on Reedbank. A respawn, debug removal, dormouse or ram gives no credit. A capped character still gets credit. |
| Cross a map, die or return to the plaza | Keep the active job and report state. The clerk can remind you where to report. |
| Choose Later or walk away | Keep the job ready. Continuing to the orchard is always possible. |
| Confirm abandonment | Clear only this job’s progress and tracker slot. Accept again at the desk. Keep combat XP and discoveries. |
| Report twice or revisit | Commit once. Later conversations recall the shipment and the orchard lead. |
| Restart or close the prototype | Clear the run as today. Character saves and multiplayer ownership need a later design pass. |

## Build order after approval

| Step | Work and dependencies | Evidence before moving on |
| --- | --- | --- |
| 1 · Talk to the conductor | Add one safe speaker, prompt, dialogue panel and input handling. Reuse the painted figure. | Keyboard and controller can open, advance, leave, reopen and walk past. Test held buttons, reconnect, menu and the exit. |
| 2 · Track a real job | In parallel with step 1, add a session-owned journal, one contract, an explicit report action and tests for the table above. | Replay the state changes without rendering. Reaching the goal stays Active until submission. |
| 3 · Connect the route | After 1 and 2, connect the clerk, steward, hunt event, tracker and Journal. Add concise dialogue variants for repeat visits. | Capture the offer, combat credit, pending report, turn-in and changed greeting. Confirm that menu and HUD always agree. |
| 4 · Play both ways | After 3, run the skip, accept, decline, abandon and return cases. Compare with the [existing replays](../../../internal/expedition/testdata/). | The no-fight trip still reaches the lookout. A fresh player can give the report without prompting from the tester. Verify both input schemes and review at native scale. |

### Implementation notes

- Use the [route landmarks](layout.md) as anchors. Keep static NPC art
  for the first pass. Add no new room, path, shop, forced stop or fare.
- [Session](../../../internal/expedition/session.go) owns run state across
  rooms. Read the source world’s [KilledAll](../../../internal/sim/sim.go)
  after the combat tick, before transfer. Match the map and patrol species.
  XP deltas fail at the cap. Dormice share the ordinary combat kind.
- [Journal.Advance](../../../internal/quest/quest.go) currently completes
  at the goal. Add an explicit hand-in option for this contract, keeping
  the existing behaviour for sample quests. Derive readiness from Active
  and progress at goal. Require a valid steward interaction to submit.
- Connect the expedition menu to that same journal. Isolate the
  [sample reset](../../../internal/menu/journalscreen.go) and
  [HUD study seeding](../../../cmd/game/combathud.go) so neither can
  overwrite live progress. Keep the existing UI studies usable separately.

## After this test

**A Fork in the Rind** could follow the matching marks on a bitten
bellfruit and the dormouse’s cheek. The player can hear the lead again
if they visited the orchard first. For now the steward gives a clue.
Add a second tracked quest only once it has a playable objective and
ending. Leave the hidden vein unrelated and the river ram naturally
dangerous. The cause of the fruit’s corruption remains open.

**Owner review.** Start with one Dewclaw and a local report, or require
three to coincide with the first skill choice? Before commissioning,
also review the controls, the provisional reward and the rule for
earlier hunts. Use game direction to settle lasting rules.

**References** · [Opening and Commission](../../studio-direction.md#caelbridge) ·
[Local quests and free travel](../../vision.md#quests) ·
[Quest Journal behaviour](../../ui/behaviour.md#quest-journal) ·
[Creature decisions](../caelbridge-creatures/README.md#owner-review--20-december-2026)
