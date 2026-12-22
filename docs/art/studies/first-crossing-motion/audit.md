# First Crossing traveller animation audit

**19 December 2026 · Baseline 6a7c2c9 · Linux x86-64, Go 1.27.5**

[Animation guide](../../animation-guide.md) · [Approved study](README.md) ·
[Runtime pose selection](../../../../internal/travellerview/travellerview.go) ·
[Playtest tuning](../../../../data/tuning.json)

**First experiment — Heavy Strike.** Compare the existing wind-up with one
that shows all six preparation poses alongside the charge. Keep contact on
tick 8. The more conspicuous movement issue is a sliding rear boot during
a running palm strike. That needs a separate moving attack treatment.

This audit covers the illustrated playtest at 640×360 and 60 simulation ticks/s.
It leaves the approved drawings and gameplay unchanged. Ticks start at 0 on
the command or first sample. Pose numbers start at 1 within each action.
Numbers called *strip* refer to the full 155-frame traveller sheet.

## Evidence and limits

The headless game produced 618 consecutive frame samples across 11 clips,
plus 24 skill snapshots at three effect settings. The local player decoded
all samples and exercised normal speed, quarter speed and single stepping.
Visual observations come from individual full-size frames and selected
sequences laid out side by side. These checks cover ordering and registration.
They leave live controller feel, handheld performance and the owner's motion
preference open. The rooms used the playtest floor and HUD. A busy finished
scene still needs a readability pass.

The simulation trace used the existing traveller test rig on a flat floor.
A stationary target one pixel inside reach isolated a successful strike from
contact damage. These results complement the game captures, where targets
can move. All 138 existing top-level tests across the four packages below
passed. The pose trace was an additional temporary diagnostic.

## Skill timing

Both skills compress 300 ms of authored preparation into eight ticks, about
133 ms. The body samples elapsed art time. The charge divides the available
ticks across its poses. At tick 7 the effect reaches its last preparation
drawing while the body is still one pose behind. At tick 8 both switch to
contact. The issue is visible in the preparation sequence. Damage and flash
timing agreed with the simulation in the tested hits.

| Tick after input | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|---|
| Basic palm, early hit | 1 | 1 | 2 | 2 | 3 | 3 | 3 | 4 | 5 |
| Heavy Strike body | 1 | 1 | 2 | 3 | 3 | 4 | 4 | **5** | 7 |
| Heavy charge and burst | 1 | 1 | 2 | 3 | 4 | 4 | 5 | **6** | 7 |
| Palm Shockwave body | 1 | 1 | 2 | 3 | 4 | 4 | 5 | **6** | 8 |
| Palm Shockwave effect | 1 | 1 | 2 | 3 | 4 | 5 | 6 | **7** | 8 |

**Severity and priority.** Moderate visual risk, first comparison. Heavy
loses the last transition into the uppercut. Palm Shockwave skips the hand's
last preparation drawing before release. A skipped pose alone
cannot establish that either action feels worse.

**Candidate for comparison.** On Heavy only, try the charge row above for
the body's first eight ticks. Use the same input, target, facing, effect
intensity and recovery as the baseline. Compare the hand against the charge
on ticks 4–8, then ask which version reads as a heavier upward blow at full
speed. Repeat on a miss. Preserve target selection, impact, damage, cooldown,
first legal follow-up and the absence of a burst on a miss. Keep Palm
Shockwave separate so its expanding wave can be judged on its own.

## Movement and reaction findings

| Action | Observed in the baseline | Assessment and next check |
|---|---|---|
| Idle | All 24 poses occur in 144 ticks. Both boots hold at the wrap. The cape changes shape while the stance stays quiet. | Keep as reference. Check the breath against a busier background. |
| Walk | With the test speed of 1 px/tick, all 12 poses repeat after 36 px. The supporting toe cycles through x148–150 at the sampled flat-foot holds. | Small within-hold drift. It returns with the next drawing. The normal full-speed input selects Run. |
| Run | The default 640 units/tick equals 150 px/s. A 72 px stride averages 28.8 ticks or 480 ms, faster than the 600 ms study. Holds alternate between two and three ticks. Both boots lift during flight. | Distance progression works. Review contact jitter at game speed before changing cadence. |
| Start, turn, stop | In the run clip, tick 2 goes straight into Run. The body and cape mirror together at 34→35. The extended leg at 54 gives way to Idle at 55. | Moderate visual risk. Compare a settling hem or a weight shift while preserving immediate directional response. |
| Takeoff | The three StartJump poses play one tick each. The anchor has already risen 6.875, 13.406 and 19.594 px respectively. The bent legs are airborne. | Review whether the crouch reads as lifting off. Compare earlier extension with identical physics. |
| Crest and fall | Strip 56 changes directly to 58 on tick 19. The peak is 72.1875 px above the floor on ticks 19–20. Strip 57 never appears in this jump. Fall reaches strip 62 before impact. | Low visual risk. Compare the crest pose on the last rising tick. Preserve ledge drops and ceiling response. |
| Land | Ground contact selects strip 63 at tick 40. Neutral input shows 63–66 and returns to Idle at 55. Held forward gives one tick of Land, then Run at 41. | Intentional interruption. The fifth landing drawing duplicates the idle stance. Preserve quick re-jumps. |
| Stationary basic attack | Contact pose 5 appears at tick 8 on the early hit and tick 11 on a miss. The empty swing holds pose 4 through tick 10. Only the hit flashes. | Matches the four-tick hit window. The flash is near the small Dewclaw at boot height, well below the palm. Review reach with the HUD visible. |
| Moving basic attack | A stationary strike replaces the running legs while the actor keeps moving. The rear support moves steadily across the floor. | Moderate visual defect. Review moving feet immediately after the Heavy timing comparison. |
| Hurt | A clipped jump produces one backward recoil. The body stays visible during the shove. The arm and cape settle as control returns. | Keep opacity and steering. Protection, restart and defeat have regression coverage. |
| Cape, hair and gear | The cape hangs lower during ascent, lifts in descent and folds on landing. A direction reversal moves the whole trailing silhouette across the body at once. | Focus on the turn and the one-tick landing. Separate equipped weapons and alternate outfits remain untested. |

### Moving palm strike evidence

From a fresh Expedition spawn, wait 30 ticks, press Right and J together,
release J after one tick and keep Right held. No target is in range. Track
the rear boot on screen row 225, immediately above the floor. The camera
stays fixed here. The blue reach rectangle is excluded.

| Tick | 0 | 2 | 4 | 6 |
|---|---|---|---|---|
| Rear sole, inclusive x | 133–138 | 138–143 | 143–148 | 148–153 |

The [approved stationary strike](README.md#basic-attack-study-1) plants the
rear toe while the other boot steps out. Here the support moves **15 px in
100 ms**. Over the first 21 movement updates the actor travels 52.5 px.
Run becomes visible again on tick 21. The 52.5 px measures total actor
travel. The 15 px measures the same boot over a shorter interval.

For a separate comparison, keep the same travel and attack window. Try
the strike with a running lower body or a deliberate travelling step.
Track one point through its support phase and check the return to Run.
Freezing the player would change the control being evaluated.

## Reproduce the baseline

Run from the worktree root on Linux with the project toolchain and Xvfb.
Keep captures in a temporary directory.

```sh
go test -count=1 ./internal/travellerframes ./internal/travellerview ./internal/creatureview ./internal/sim
d=$(mktemp -d)
go build -tags ebitenginevmguest -o "$d/game" ./cmd/game
(cd factory/capture && go build -o "$d/host" .)
for name in card-259-heavy card-259-palm melee-defeat hud-attack-ordinary controls-walk-jump
do
  xvfb-run -a "$d/host" -env ARCANE_EXPEDITION=pump -scenario "scenarios/$name.json" \
    -out "$d/$name" -sock "$d/game.sock" -- "$d/game"
done
```

For individual ticks, work on temporary copies of the scenarios. Advance
one tick and snapshot after each update. Replay the same prefix for each
batch of up to 16 snapshots. Use `-env ARCANE_TRAVELLER=1` before `--` for
a fresh clip without a V press. Leave that setting off when the script
already presses V to enable the traveller.

| Clip | Samples | Start and input |
|---|---:|---|
| Idle | 150 | Fresh Expedition, no command |
| Run | 64 | After 30 ticks, Right at 2, switch to Left at 35, release at 55 |
| Walk | 42 | After 30 ticks, Right at 0, release at 38. Pass a copy of data/tuning.json with player.walk_speed set to 256 via ARCANE_TUNING. |
| Jump and forward jump | 64 + 48 | After 30 ticks, Space for one tick, neutral or holding Right from takeoff |
| Hurt | 42 | Follow contact-clip through neutral-before-contact, sample the next tick as 0, release Right at 1 |
| Basic hit | 40 | Follow melee-defeat through in-reach, tap J for one tick |
| Basic miss and moving miss | 40 + 32 | After 30 ticks, tap J for one tick, neutral or holding Right |
| Heavy Strike and Palm Shockwave | 48 + 48 | Follow each card-259 scenario to the Y press for the right-facing 100% hit. Start at that press, release after one tick. |

To reproduce the numeric skill rows, use the hit cases of
[TestContactPoseLandsOnTheResolvedTick](../../../../internal/travellerview/combat_test.go).
After each step through resolution, record `r.a.Frame() - tag.First + 1`
and, when present, the pose returned by `r.a.Effect()` plus one.
See [the timing table](../../../../internal/travellerframes/timing.json),
[effect durations](../../../../internal/travellerframes/effects.go) and
[hit resolution](../../../../internal/sim/attack.go) for the corresponding
clocks. The test checks contact. It can pass while a preparation pose is
missing.
