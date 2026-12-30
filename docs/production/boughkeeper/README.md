# Boughkeeper · Waterfall forest

## Owner review · 29 December 2026

The owner approved [the painted portrait](portrait-v1.png) in revision
`boughkeeper-concept.2`. No changes requested. Use its warmth and level
of detail as a reference for the remaining Wave 1 portraits.

The studio generated the portrait from the Boughkeeper side-view study
with the Bellfruit Dormouse and River Ram portraits as style references.
Keep the painting separate from game assets. The gameplay sprite,
animation, sound and encounter still need their own reviews.

Approved PNG SHA-256
`1e6c12b017780c52aa5fc0ba1436b6b43074bc61aced22fdb0fc92849a75647c`.

## Motion study · In production

The [design sheet](../monster-library/boughkeeper.json) records the current
proposals and open tuning. The [first pose](../../art/studies/boughkeeper/boughkeeper.lua)
establishes the lantern eye and the weight below the hooks. The
[animation](../../art/studies/boughkeeper/boughkeeper-motion.lua) adds the
helmet moss, leaf engraving, shears, moving liquid and trailing basket.
The [forest and limb](../../art/studies/boughkeeper-crossing/mist.lua)
are temporary layers for checking scale at N08 D1.

The [strip](../../art/studies/boughkeeper/boughkeeper-motion.png) holds
72 poses facing right, then 72 facing left. The draft strike adds
20 more facing right and 20 facing left. Each cell is 104 × 88.
On the 60 Hz clock, play these tags with suffixes `_right` or `_left`.

| Clip | Poses | Ticks per pose | Playback |
|---|---:|---:|---|
| Idle | 12 | 12 | Loop while pruning |
| Patrol | 16 | 6 | Move 2 px per pose along the limb |
| Turn | 11 | 3 | Start in the named direction and finish reversed |
| Pursuit | 16 | 3 | Same distance per pose at twice the speed |
| Hurt | 7 | 3 | Recoil against the fixed hooks and recover |
| Defeat | 10 | 6 | Hold the unlit final pose until removal |
| Pruning Strike | 20 | 6 × 6, 10 × 3, 4 × 6 | Hold both hooks in place |

The two resting grips sit at (28, 14) and (76, 14). Each hand holds
its world position for half a stride. The anchor at (52, 81) is the
base of a proposed 38 × 40 px contact area. Leave the shears, globe
and hooks outside it. The library shows 22 px of clearance. In the
crossing study the limb rises another 51 px when unloaded. The player
can watch in safety at either bank. The retreat button turns the runner
back before passing the machine. Contact interrupts the attempt and
returns the player to cover. The study has no combat or rewards.

### Sound plan

**Proposal.** A patient gardener should sound busy even when the path
is clear. The leather strap takes the strain just before each brass
click. Save the hollow gulp of liquid mana for a jolt. The Tough form
gets a heavier catch. Its idle shears and turn stay quiet.

| Moment | Trigger and sound | What the player can read |
|---|---|---|
| Branch loads | One low creak when the limb starts bending under the hooks. | Wait on the bank or turn back. |
| Hook seats | On entering gait poses 1 and 9, alternate a short and a muted brass catch. Skip a planted start after idle. | Follow the patrol through mist. Clicking alone says nothing about clearance. |
| Basket clears | Shake wet leaves once when the rising contact area clears the Traveller’s head. Suppress this cue if the path remains blocked. | Run under the rebounding branch from either side. |
| Contact | Reuse the jacket shove only when the Traveller takes damage. | A brush hurts and the machine keeps moving. |
| Surviving hit | Tap the casing on impact. Let the glass slosh trail the recoil. A missed swing gets only the existing sleeve sound. | Prepare for pursuit after a landed hit. |
| Defeat | Replace the hurt sound with a slowing ratchet. Let the last tooth catch as the eye goes dark for good at pose 7, 600 ms into defeat. | The hanging machine has stopped. |

**Pruning Strike remains a proposal.** Only after provocation, start a
rising spring whine when the eye turns amber and the shears spread.
Step out of reach. Cut the whine if interrupted. Snap the blades only
on closure, including a miss. Play the jacket only on confirmed player
damage. A soft latch as the head lifts marks the recovery opening.
Keep that warning out of routine pruning. The draft opens with amber
flashes at 0 and 400 ms. It lunges at 600 ms,
snaps at 750 ms and latches at 1.1 s. The right blade reaches from
(90, 68) to (100, 79) in the cell. Mirror that line on the left.
Try one hit on closure. The review scripts the response. Actual reach,
damage and interruption rules remain open.

#### Placement and mix

The [D1 crossing](../waterfall-forest/brief.md#audio) owns the wood,
foliage and falls. Keep the forest music moving through the encounter.
Thin the spray under the creak and leaf shake. Leave the cliff's
stone scatter distinct. If a warning coincides with hook movement,
drop the click first. Preserve the jacket's first 45 ms.

The [draft effects](audio/) use mono 16-bit PCM WAV at 44.1 kHz. Try three
hook takes under 120 ms each. Use one movement voice for the nearest
machine. Hook plants are 800 ms apart on patrol and 400 ms in pursuit.
Try one audible plant per pursuit cycle in a crowd. Suppress stale
events on pause, restart or a held pose.

#### Event and listening checks

- The [field observer](../../../cmd/game/field_events.go) already reads
  `HitBy`, `Swing.Hits` and `KilledAll`. Monster movement and reactions
  currently select Dewclaws. Boughkeeper needs its own routing and
  hook events. The branch exists only in the study.
- The [library](../monster-library/tools.md#edit-records) plays one
  example at clip start. Check the second hook and clearance against
  the moving branch separately. The gait, hit, defeat and strike clips
  have draft sounds bound.
- Each effect had its own sound designer session. Review
  takes alone and in sync on the private desk as a batch. Test both
  directions muted, then with falls, a second hunter and repeated hits.
  Can a listener distinguish waiting, passing and taking damage after
  ten crossings? For Pruning Strike, compare a miss and an
  interrupted windup. Check again in the game mix before release.

### Reproduce the review

From the repository root with the art environment active, set
`PIXELAITE_PX` to the main checkout's `tools/pixelaite/px/px.lua`
when running in a worktree.

```sh
python3 docs/production/monster-library/crossings/render.py
python3 docs/production/monster-library/crossings/review.py > /tmp/crossings.html
tools/art/review monsters --check
```

Open the export at native size. The second tab holds the
[Veilwing study](../veilwing/). Select **Play with sound** for the mix.
For a reliable contact check, seek to 4.8 s on Boughkeeper and run.
Wait for the branch to rise to cross safely. Try retreat
and repeat from the opposite bank. Compare the hooks and contact box at
half speed. Compare **Pruning Strike** with each attack response.
In the Monster Library, inspect both facings and the power
down pose. Before integration, test the crossing and return on controller
with first-time players, first muted and then with sound.

## Sound comparison · 30 December 2026

The owner liked the animation in `wave-one-crossings.1` and heard too
much treble on the monsters. The [comparison](weight/compare.html)
keeps the original Boughkeeper recordings as A. The owner preferred
[version B](weight/) in `boughkeeper-weight.1` on 30 December 2026.
The Monster Library and the shared crossing use those ten takes.
The forest cues and Traveller stay unchanged. Game integration remains open.

Compared export SHA-256
`e9fbd8ecb9f7e0787f58d2db55bc55187d6ef3ae47b481d8a180c23ec28cb267`.

- **Hook** uses friction and a wood knock under the existing brass seat.
  The same three plants serve both gait speeds.
- **Hurt** adds a buckling plate and two lower sloshes in the glass globe.
- **Pruning Strike** puts a rough winding sound under the spring. The
  casing recoils as the shears close at 750 ms, even on a miss.
- **Shutdown** carries the loose teeth down to a heavy lock at 600 ms.

The [texture sources](../../../tools/audio/combat/foley/README.md) are
Kenney's CC0 Impact Sounds. A short plank impact gives the machine a
hollow body. Filtered snow crunch supplies the grain of straps and gears.
The lower resonances have upper partials to carry them on small speakers.

### Rebuild and compare

Use the same art environment as the crossing export above.

```sh
python3 docs/production/boughkeeper/weight/match.py
python3 docs/production/boughkeeper/weight/export.py > /tmp/keeper-ab.html
```

[Matching](weight/match.py) uses the K-weighted energy of each complete
44.1 kHz gesture, including short transients. The ten pairs have identical
sample counts. Compare both takes of the full sequence or isolate any
action. Playback uses the original animation tags, a single audio clock
and the same selected take, gains and optional background on each pass.

The browser check rendered each option at 48 kHz, alone and with the
waterfall and nearby fight together. Across 60 renders the highest sample
peak was −6.88 dBFS. The full sequences differed by at most 0.04 dB in
K-weighted level. For future monsters, follow the
[weight, body and detail guidance](../../audio/README.md#monster-weight).
