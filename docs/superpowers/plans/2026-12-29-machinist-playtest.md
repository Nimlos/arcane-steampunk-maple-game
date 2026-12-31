# Machinist on Reedbank Trail

**31 December 2026 · In-game trial**

Open Character and choose **Machinist trial**, or run `make machinist`.
The [playable guide](../../../spikes/snap-shut/README.md) gives the current
controls and timings. The plan below records the earlier design targets.

**29 December 2026 · Owner approved the two-preset trial**

The [playable build and controls](../../../spikes/snap-shut/README.md) cover all six skills.
The owner liked the revised sounds in revision 6 and asked for changes
to Trade Places and more work on Grand Assembly. Try the jumping swap
and check the new pincer timing. Physical controller review remains open.

Can a player set a trap, escape through it and catch two Dewclaws with one
tap? Watch what they do when the next pair arrives. Choosing to set it up
again tells us more than completing a prompted sequence.

Start with **Snap Shut, Trade Places and Gravity Grenade**. Then let the
player retry the same encounter with **Grand Assembly, Copper Dividend
and Bubble Glass** added. The first run tests whether the player can put
the shells where they want them. The second asks whether the wheel is more
valuable as an escape or as the centre of a mechanical crab.

Use two temporary rank I presets in the [standalone trial](../../../spikes/snap-shut/README.md).
Keep the free strike, jump, movement and guard in both. Show the preset on
pause and restart the drill when switching. Leave the regular expedition,
its level 1 skill choice, route files and saves alone. Rank upgrades, job
selection and specialisations stay outside this test.

## Start with the playable claw

Run `go run ./spikes/snap-shut` from this branch. At `71083f6` only Snap
Shut is playable. The trial is silent. Press **2** or cycle once with the
left shoulder, then tap **L** or the top face button. Watch the arrow
pick the nearer shell and the jaws catch both.

In a 640 × 360 replay with a simulated controller, the arrow was over the
first shell on update 7. Both health bars dropped on update 12 and the
message read “Both caught”. The second shell sat partly outside the right
bracket. Try a short highlight on each struck shell so the second hit
reads with the message covered. Keep the arrow for the primary target.

Preserve the [one-tap rules](../../../internal/sim/snap.go). One press
chooses reach and price. The nearest clear target on either side can change
through the closing update. Holding never adds a cast. The older manual
release and rear-only aiming exercise no longer describe this build.

| On the first update | MP | Close on update | Damage per shell |
| --- | ---: | ---: | ---: |
| Within 48 px, or no target | 3 | 3 | 13 on a hit |
| Beyond 48 through 144 px | 5 | 12 | 17 on a hit |

Keep the 48 × 16 px gap, two-hit limit and 19 updates of recovery.
A fresh guard during flight trades the bite for one frontal block over
ten updates. Check nearest-target changes in midair, a miss, blocked sight,
low MP and a held button through recovery in the [existing replays](../../../spikes/snap-shut/trial/trial_test.go).

## The first encounter to build

Keep Nearest, Catch both and Hunt. Add **Escape** on a temporary strip of
the same bank. The [first two patrols](../../../data/routes/caelbridge/reedbank.json)
have separate bounds and a safe stretch between them. The existing pair
drill fixes each shell in place. Give the practice pair a **shared walkable
patrol** so the pull has room to work. Preserve normal patrol limits in Hunt.

Try the following replay at 60 updates per second. Use ordinary 30 HP shells,
60 starting MP and [normal regeneration](../../../data/tuning.json).
Begin at x264, facing right. Start shells at x210 and x318 walking toward
the player at 0.5 px per update. Mark a practice press above x264. Show
where it will strike and let it fall once, on update 66. It belongs to this
drill only. A late player takes a hit. A wheel can take it instead.

| Update | Player action | Watch for |
| ---: | --- | --- |
| 1 | Throw the wheel right. | It lands clear at x408. |
| 30 | Drop the grenade at your boots. | Its petals open at x264. The fuse stays there. |
| 54 | Swap as the press falls. | The player reaches x408. The wheel catches the strike 12 updates later. |
| 72–81 | Walk left ten updates. | End at x383. Let the grenade fire by itself. |
| 102 | Watch the ring close. | A drop armed on update 30 starts pulling the survivors to x252 and x276. |
| 114 | Tap Snap Shut once. | At update 125 both shells take the ranged bite. Check each defeat once. |

Try eight updates of inward motion, then hold the pair in place through
update 125 (24 updates total, including the pull). This lets the player
see the pair settle before tapping. Resume pursuit if they survive.

The step back matters. At x408 the farther shell at x252 is **156 px**
away. It fails the 144 px reach check even if its body overlaps the gap.
Repeat from x408 for a single catch. Then try the step without prompting.
If players repeatedly expect two catches straight after swapping, compare
a 120 px wheel throw with the 144 px throw before changing the claw.

Count **16 MP spent** across the three actions, separately from regeneration
and the passive refund. At the proposed damage values, a shell caught by
both shock and grenade has 4 HP left before the bite. Replay without the
shock to check that the grenade and the ranged bite alone still finish
both. Try a close bite instead. With no shock it leaves 2 HP on each.

## Build one skill at a time

Each skill has a separate implementation and tests.
All new numbers are starting proposals. Find the trial settings in
`internal/machinist/trial/tuning.json` in the standalone build. Keep the
[existing combat data](../../../data/tuning.json) shared and unchanged.

- [x] **Snap Shut baseline.** The single press and two-shell catch run in
  the spike. Physical controller feel and the live sound still need review.
- [x] **Trade Places.** Spend 5 MP to throw one wheel up to 144 px.
  Try a six-second cooldown from launch. Throw while standing or jumping.
  Aim for the highest open landing at the end of the throw, up to 144 px
  above release. Hold Down to reach the lower path. Once the wheel lands,
  tap again within two seconds of launch to swap for free across gaps
  and between platforms, even in the air. A monster on the wheel can deal
  contact damage on arrival. A wall or obstructed landing blocks the swap
  and leaves time to retry. Try both routes with 5 (Banks). A blow on the old
  spot within 30 updates spends the wheel on one shock for 11 damage to
  up to two foes within 48 px. A clean swap deals zero. Test the press
  early, on time and late. Include a second blow and expiry at the boundary.
  In Hunt, use a shell colliding with the abandoned wheel as the blow.
- [x] **Gravity Grenade.** Spend 6 MP to lob 144 px ahead or use Down
  to arm at the feet. Start eight seconds of cooldown on a valid throw,
  including a miss. Ignore another press in flight. Once open, collapse
  for free on a fresh press or after 72 updates. Resolve both together
  only once. Pick up to four nearest enemies within 96 px, breaking
  ties by spawn ID. Deal 15 each once. Slide along clear ground, stop at
  walls and ledges and keep a planted practice target still. Only hit
  survivors pursue. Test five targets, a miss and the Escape replay.
- [x] **Grand Assembly.** In the full preset, spend 12 MP to build a
  crab at the feet. Hold to build on a live, unswapped wheel and consume
  it instead. Try a 12-update hold threshold and 24-second cooldown.
  If that wheel expires mid-hold, reject the remote cast without charge.
  Try a 96 px reach on either side along clear ground. Both pincers
  together hit up to four bodies once each for 26 damage. Test the first
  closed pose as the impact point, 25 updates after launch. Select targets
  on that update so a moving shell can enter or leave the sweep.
  Test a target under both claws, a fifth outside the cap, a planted
  grenade still ticking and a failed swap after the crab takes the wheel.
- [x] **Copper Dividend.** In the full preset, return 1 MP once when
  a ranged bite hits. Light one tooth on the cuff. Repeat Catch both
  from full mana. Expect 56 MP at closure versus 55 in the opening
  preset. Check the cap, a close hit, miss, recall and guard. None of
  those four outcomes earns a refund.
- [x] **Bubble Glass.** In the full preset, a confirmed plate block
  grants a two-second bubble. Try absorbing 5 damage total. Replace
  the bubble on another block. Never stack it. Set up a distant throw
  with an incoming frontal contact, guard, then take a separate 10-damage
  blow while shielded. Expect 5 HP lost, then 10 on an unprotected hit
  after recovery. Repeat after expiry, from the rear and on an empty
  guard. A wheel catch cannot grant the bubble.

## Controls and shared rules to try

| Action | Keyboard | Standard controller |
| --- | --- | --- |
| Snap Shut | L | Top face |
| Trade Places | K | Right face |
| Gravity Grenade | I, Down + I to drop | Left trigger + right face, add Down to drop |
| Grand Assembly | U | Left trigger + top face |
| Strike, jump, guard | J, Space, G | Left face, bottom face, right shoulder |
| Cycle drill, retry, pause | 1–5 select, R, Tab | Left shoulder, Start, Back |

Passives need no binding. Implement the shared input handling with the
first skill that uses each control. Wake practice on any valid action.
Use the [chord guard](../../../internal/chord/) so changing a modifier
mid-press never fires a second action. Today either trigger recalls the
hooks. Keep that recall and require a fresh face press for the next skill.
Show the current action on screen, especially **Swap**, **Burst** and
**Wheel spent**. Move the full controls list to pause.

Allow one wheel, one grenade and one claw at once. Let deployed devices
continue while the hooks fly. Reject new skills until the claw recovers.
Try 14 updates of recovery after throwing or swapping the wheel and 19
after throwing a grenade. Keep the free second presses available once
armed even while the next throw is cooling down. A rejected action spends
nothing. Freeze timers on pause or device loss, preserve Snap Shut's
interrupt behaviour and require fresh input on return. Retry, defeat and
preset changes clear devices, held actions, cooldowns and shields.

Resolve a swap before the incoming blow. Apply grenade movement before
the claw picks its final target. Preserve [hit and defeat accounting](../../../internal/sim/attack.go)
while replacing outward knockback with the pull. Keep the pair 24 px
apart through the follow-up. Check a simultaneous fuse and bite for
duplicate kills, stale targets and lost XP.

## Playtest handoff

1. **Gameplay.** Start with `$gameplay-programmer` on Trade Places and
   the practice press. Add Gravity Grenade next. Review Escape with the
   owner before tuning the full preset. Grand Assembly depends on the
   wheel. Both passives depend on confirmed claw events.
2. **Animation and sound.** Bring `$art-director` and `$audio-director`
   to the first replay. Use the same input trace. Test at 640 × 360
   muted first. Check the safe landing, abandoned wheel, armed ring,
   both shell reactions and remaining shield without reading the HUD.
   Give each independent effect its own session.
3. **Audio timing.** Use the accepted private Trade Places II, Gravity
   Grenade III and Snap Shut XII studies. Preserve the air, both whistles
   and five rotating catches. Keep out hum and percussion. The 700 ms
   flight is longer than the 11 updates between press and ranged contact.
   The revised edit compresses the full sweep and gives close casts a puff of air.
   One catch per group, a separate miss, no catch on cancel. Trigger the
   wheel response only on impact and stop suction at either burst.
   Check enemy warnings over the Reedbank mix on speakers and headphones.
4. **QA.** Run the same drill on keyboard and pad with both presets.
   Record the first unprompted double catch, missed swaps, accidental
   recalls and waits for MP. Hunt for ten minutes. Ask what the player
   saved the wheel for. Check pause, disconnect, defeat and retry, then
   replay the normal expedition. Verify native and offline builds before
   sharing the trial privately.

### Source notes

The earlier studio studies are on local branches. Read them with
`git show <revision>:<path>`. The one-tap build takes precedence for
targeting. The listening approvals cover the reference mixes only.

- `938740c` · `docs/production/adventurers-codex/skills/machinist.json`
  and the adjacent README record the six skills and the opening three.
- `938740c` · `docs/production/adventurers-codex/machinist-audio/README.md`
  and `docs/art/studies/adventurers-codex/skills/machinist.md` cover
  the earlier listening decisions and movement studies.
- `17ca7fa` · `tools/audio/studies/snap-shut-vii/review/README.md`
  records the approved XII exports on the [private desk](../../production/art-previews.md).
- `1f40f2e` · `docs/superpowers/plans/2026-12-24-snap-shut-playtest.md`
  records the first single-skill proposal.
