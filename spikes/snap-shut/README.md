# Machinist on Reedbank Trail

Run `make machinist` or open **Character** in the game and press **C**
(left trigger on a controller). You start in Trio with all six rank I
skills. **Tab** or **Back** pauses and shows controls. Press **Esc** or
the right face button while paused to end the trial. Your adventure resumes
from the same Character page. The loan, XP and tally stay inside the trial.

The [game and standalone comparison](../../internal/machinist) share
the same input, simulation, effects and controls. The game takes the
music, effects volume and personal effects settings from your trip.
Run `go run ./spikes/snap-shut` for the separate listening comparison.
Only that command offers the previous edits on **V**.

## Hunt for ten minutes

Start with **9 · Trio** between the pier and the first raised bank.
Try **6 · Pair** for the same length of time. Both use a shared patrol.
Trio adds a third ordinary Dewclaw near the pier. The distant patrol,
five-second respawn, mana costs and cooldowns stay the same.

Run right to the yellow grass and lob **I** between the first two shells.
Take a short step closer, tap **I** again once the petals open and tap
**L** as the shells meet. Watch the third shell. When do you want to
swap with the wheel, and when would you spend it on Grand Assembly?

Press **Tab** before switching to see elapsed play time, kills, double
catches, MP denials and deaths. A double catch counts one Snap Shut that
hits two targets, even if they survive. MP denials count casts rejected
for insufficient mana. A defeat keeps the tally. **R**, changing kits
or selecting a drill starts a fresh tally. Nothing is saved.

The [pacing test](trial/trio_test.go) uses the same decisions at three
input intervals and three offsets. Each row totals nine simulated
ten-minute hunts. Empty time measures when every shell on the opening
stretch is waiting to respawn. The script steps in for a grenade follow-up,
swaps at close range and favours a remote crab when available.

| Patrol | Kit | Empty time | Kills | Double catches | MP denials | Deaths |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Pair | Opening | 34.9% | 1,461 | 0 | 0 | 0 |
| Trio | Opening | 23.5% | 2,172 | 258 | 0 | 0 |
| Pair | Full | 30.6% | 1,390 | 0 | 0 | 0 |
| Trio | Full | 19.6% | 2,170 | 184 | 0 | 4 |

This route favours getting into range early. Pair also supports double
catches by [waiting for the shells](trial/pair_test.go). A separate run
with only the grenade cooldown shortened from eight seconds to six gave
Trio's opening kit 51 MP denials and its full kit 256 double catches.
Keep eight seconds for the comparison. Try both hunts by hand to judge
the pace and whether the wheel still offers a useful choice.

Run `go test -count=1 -v -run TestHuntPacing ./spikes/snap-shut/trial`
to repeat the table.

## Compare the passives

Press **7** or **8** to watch a short replay. **C** switches only the
selected passive and repeats the same inputs. **A** is the original and
**B** is the version approved in revision 13. Both start on B. **E** plays it again.
After the result, the same setup waits for your first action. Press **R**
to skip straight to practice.

- **7 · Copper Dividend** starts with 8 MP. Tap **L** to catch both.
  Each version returns 1 MP at the bite. Watch for B’s spark travelling
  from the claw to the backpack and the pulse on the MP counter. Throw
  **I** as you reach 6 MP, then tap **I** again once the grenade opens.
- **8 · Bubble Glass** starts between two approaching shells. Run right
  and tap **L** together. Hold **G** while the claw is out, then step
  left after the block. A tap covers 10 updates (167 ms). B lets you
  hold for up to 16 (267 ms) and pushes a blocked shell up to 24 px.
  Try starting the guard early. The replay starts it late enough for
  both versions to block so you can see which shell spends the shield.

Both selections carry into the full kit in drills **1–6** and **9**. Check **Tab**
to see which versions are active. **F** switches kits. From a passive
drill it takes you to Nearest with the opening kit.

## Try the escape

Press **4**, then **E** to watch. Press **R** for a fresh attempt.

1. Tap **K** to throw a flywheel past the pair. Look for its mint landing mark.
2. Hold **Down** and tap **I** to plant a grenade at your boots.
3. Tap **K** again as the press starts to fall. The wheel takes your place.
4. Take a short step left. Let the grenade draw the shells together.
5. Tap **L** as they meet. Watch both health bars.

Practice waits for your first action.
In Hunt, Pair and Trio the patrols move immediately. Switching kit resets the
current drill. A defeat restarts it with the same kit.

| Action | Keyboard | Standard controller |
| --- | --- | --- |
| Move and jump | Arrows or A/D, Space | Stick or D-pad, bottom face |
| Free strike | J | Left face |
| Snap Shut | L | Top face |
| Guard during a thrown snap | G | Right shoulder |
| Trade Places | K, add Down or S for ground | Right face, add Down for ground |
| Gravity Grenade | I, add Down or S to drop | Left trigger + right face, add Down to drop |
| Grand Assembly | U | Left trigger + top face |
| Nearest, Catch both, Hunt, Escape, Banks, Pair | 1, 2, 3, 4, 5, 6 | Left shoulder cycles |
| Copper Dividend, Bubble Glass | 7, 8 | Left shoulder cycles |
| Trio | 9 | Left shoulder cycles |
| Switch this passive and replay | C | Left trigger + left face |
| Opening or full kit | F | D-pad Up |
| Replay passive in 7–8 or Escape in other drills | E | Click right stick |
| Retry | R | Start |
| Pause and controls | Tab, Esc or P | Back |
| Toggle sound | M | Click left stick |
| Toggle music only | B | Keyboard only |
| Compare sound edits in the standalone build | V | Keyboard only |

For trigger combinations, press the trigger first and let go of the face
button first. Either trigger recalls open hooks. Changing the modifier
during an Assembly hold cancels the build. Pause interrupts casts and
freezes deployed devices. Release held buttons before trying again.

## Compare the opening patrols

With the full kit, select **3 · Hunt**, then try
**6 · Pair** with the same inputs. On a controller, cycle past Banks
with the left shoulder. In Pair the first two Dewclaws share the ground
between their patrols. They can chase you across the middle if they
survive. The third patrol, original Hunt and expedition route are unchanged.

1. Run right off the pier and stop near the last clump of tall yellow grass
   before the first shell. Lob **I** between the two as they approach.
2. Tap **I** once the petals open or let the fuse run down. Step a little
   closer and tap **L** as the shells come together.
3. Check who is still chasing. Retry with **R** and stay where you threw
   the grenade. Does taking the step feel worth the risk?

The [matched replay](trial/pair_test.go) throws from x286. Hunt leaves
84 px between the shells. Pair pulls them to 24 px apart. Walking 10 px
leaves the second shell just beyond reach. Walking 12.5 px catches both.
The grenade and ranged bite cost 11 MP before regeneration and Copper
Dividend, regardless of how many shells they hit.

## Chain the devices

In **2 · Catch both**, throw **K**, wait for the mint mark and tap **L**.
The wheel prompt reads **After bite** until the jaws close. Press **K**
again as soon as it says **Free**. Try the same sequence with **I** to
burst an armed grenade. On a controller wait for closure before pressing
the trigger, since a trigger recalls the claw during flight.

Swap and Burst accept a fresh press starting one update after closure.
Early presses do not queue. New casts still wait for the claw to recover.
Swapping also starts its own recovery. The original device timers continue.

## Throw a grenade while jumping

Select **2 · Catch both** in either kit. Jump with **Space** and tap
**I** on the way up. Keep steering. Once the petals open, tap **I**
again to catch both shells before you land. On a controller, jump with
the bottom face button, then use left trigger + right face for the lob
and again for Burst.

Try **Down + I** over a shell. The grenade falls straight below the
release point even if you keep moving. On the ground this still plants
it instantly. In **5 · Banks**, jump until your boots clear the first
shelf and lob forward. The violet mark shows which floor will catch it.

## Trade places between platforms

Press **5** for Banks. Tap **K** to toss the wheel onto the first shelf.
When the landing mark turns mint, tap **K** again to swap onto it. Wait
for the six-second cooldown and repeat to climb to the next shelf.
You can jump during the throw or exchange. Press **R** to retry from
the same spot and try **Down + K** to land beneath the shelf.

## Try a jumping swap

Press **2** for Catch both. Jump with **Space** and tap **K** on the
way up. When the wheel lands beside the shells and its mark turns mint,
tap **K** again. The swap works before you land. The shell can hit you
on arrival. In the full kit, repeat the throw after **R**, then hold **U**
instead of swapping. Both health bars should drop as the pincers close.

## Hear Grand Assembly

Select **2** with the full kit. Tap **K** and hold **U** as
soon as the wheel lands. Watch the two shells take one hit as
the pincers close. Press **R** and tap **U** without a wheel for an empty
close. For a close-range hit, press **1** and tap **U** beside the shells.
**R** clears the cooldown for another attempt.

With the throw at tick 0, the wheel lands at tick 12. A hold started on
tick 12 or 13 is for the wheel only. Releasing early keeps the wheel and
costs no MP. From tick 14 a tap also builds locally. Tick 108 is the last
start that can finish a 12-update hold before the wheel expires at 120.

Listen for the weight as the legs compress and again as the pincers
recoil. Try three catches to hear the variations. Use the
[blind comparison](sounds/README.md#blind-comparison-with-revision-9)
to compare against revision 9. **V** switches to the earlier trial
with only the shell response for this skill.

## Compare the sound edits

Use the standalone build for this comparison.

Start with **Revised**. Press **B** to take the music out, then **2**
and **L** to catch both shells. Let the sound finish. Press **V** to
switch to **Previous**, then **R** and **L** to repeat the same catch.
Listen for the air, the two whistles and the ring after the bite.
**Tab** shows the current edit and music setting.

Turn music back on with **B**. Press **E** to hear the wheel, grenade
and catch in sequence. After the replay, press **V** and **E** to compare.

## Opening kit

- **Snap Shut** picks the nearest reachable shell on either side while
  you move, turn or jump. Up to 48 px costs 3 MP for 13 damage on update
  3. Through 144 px costs 5 MP for 17 damage on update 12. The price stays
  fixed when the target changes. One other reachable shell overlapping
  the 48 × 16 px gap can be caught. A miss still costs MP. Press again
  19 updates after closure. Guard during flight to trade the bite for one
  frontal block. The base window lasts ten updates.
- **Trade Places** throws up to 144 px forward for 5 MP. It aims at
  the highest open landing at the end of the throw, up to 144 px above
  the release. Hold Down to aim at the lowest landing. Once the wheel
  lands, tap again within two seconds of launch to swap for free.
  The wheel stays at the departure side. You can cross gaps and swap
  onto monsters. Normal contact damage applies. Solid walls and blocked
  landings still stop the exchange. The press in Escape or a
  shell in Hunt can strike the abandoned wheel within half a second
  for an 11-damage shock.
  Wait six seconds from launch for the next throw.
- **Gravity Grenade** costs 6 MP. Lob 144 px forward or drop in place.
  Airborne throws and drops take 18 updates to reach the first floor or
  shelf at or below your boots in the target column. A blocked flight
  or missing landing costs nothing. Tap again once the petals open to
  burst early for free. Otherwise the fuse lasts 1.2 seconds from landing.
  Up to four foes within 96 px take 15 damage
  each and slide within their patrols. Throws recharge in eight seconds.

## Full kit

- **Grand Assembly** costs 12 MP and recharges in 24 seconds. Tap and
  release on the ground to build the crab at your feet. With a wheel
  landed, hold for 12 updates to spend it on a distant crab. Try this in
  Catch both. The crab hits up to four foes for 26 each when the pincers
  close. A foe can move into or out of reach while the crab unfolds.
- **Copper Dividend** returns 1 MP on a successful ranged snap. In Catch
  both, one tap from full mana leaves 56 MP at closure. The opening kit
  has 55 MP at the same moment.
- **Bubble Glass** gives a five-point shield for two seconds after a
  plate block. Blocking again replaces the shield. The [matched
  replays](trial/passives_test.go) check the same shield strength in both
  versions and which contact uses it.

## Build and verification

The game includes the field music and creature responses. A checkout
without the [local studio effects](sounds/README.md) still runs all nine
drills. The standalone comparison is silent until the local files are
prepared. For a private studio comparison on the desktop, run

```sh
python3 spikes/snap-shut/prepare_audio.py
python3 spikes/snap-shut/offline.py /tmp/Machinist-Reedbank.html
go test -count=1 ./internal/sim ./spikes/snap-shut/trial
xvfb-run -a go test -count=1 ./internal/machinist ./cmd/game
```

Open the saved HTML in Chrome. The private review page offers the file
for download. Keep builds with private audio on the studio desk.

The [Escape replay](trial/kit_test.go) checks the shock on update 66,
burst on 102 and double catch on 125. Standing still after swapping catches
only one shell. The other sits 156 px away. Ten updates left puts both
inside 144 px. The [long hunt](trial/kit_test.go) exercises ten simulated
minutes per kit in each hunt. See [trial tuning](../../internal/machinist/trial/tuning.json) and the
[playtest plan](../../docs/superpowers/plans/2026-12-29-machinist-playtest.md).

## Owner playtest · 29 December 2026

The owner played `machinist-reedbank.1` from `f717ec6` and liked how the
gameplay felt. They wanted more artwork throughout the trial. Keep this
build as the gameplay comparison for the next visual review, including
the 144 px throw and the short step back. The owner did not single out
the throw distance. Hardware, listening and balance checks remain open.

### Machinist and Snap Shut review

The [Machinist study](../../docs/art/studies/machinist) follows the
[approved V2 concept](../../docs/production/machinist/art-direction.md).
Compare with the wrist winch in `machinist-reedbank.2` at `119ccbb`.
The Traveller wears the red Winch jacket. The claw floats above the open
glove, with the three brass plates behind the shoulder and a pointed
grenade below them. The original stride, controls, timing and live mix
carry over.

At 640 × 360, press 2 then L to follow the claw from the glove to the
target and back. Press E for the left-facing double catch. Each shell
gets a separate burst. Check whether both catches read with the message
covered. Press 1 then L to check the lower jaw against the grass.

### Second art pass across all six skills

The owner liked the floating claw in `machinist-reedbank.3` at `49e110d`
and wanted another pass on the art. Use that build for comparison.
The audio files and mix are unchanged. See the [animation notes](../../docs/art/studies/machinist/README.md#six-skill-assembly).

| Try this | Watch for |
| --- | --- |
| E | Violet flows to the player and gold to the wheel. The press sends the shock both ways. The grenade folds inward, flashes once and leaves both shells visible. |
| F to enable the full kit, then 2 and L | One copper tooth rises from the glove when the double catch refunds MP. |
| 2, K, then hold U half a second after throwing the wheel | The crab unfolds around the wheel. Compare with a tap of U after retrying to summon at the boots. |
| With the full kit, try a thrown L and press G before it lands as a shell approaches | A successful block raises the glass shield. The next absorbed blow fractures its outer pane. |

### Grand Assembly entrance

After playing `machinist-reedbank.4` at `3cdf6b1`, the owner asked for the
crab to emerge from the Machinist’s back. In the full kit, tap U to see
the clasp rise behind the shoulder and the legs open above the wearer.
Press R, throw K and hold U after the wheel lands. Follow the violet
heart to the wheel. The [launch](../../internal/machinist/assembly.go) spends mana and starts
recovery and cooldown. Damage, flashes and the shell response follow
25 updates later on the first closed pose. The feet brace at update 12.
A successful catch adds compression and recoil during the five closed
updates. An empty close keeps the lighter pose.

The skill bar retains its existing labels and cooldowns. Review any new
icons separately under the [interface guide](../../docs/ui/style-guide.md).
