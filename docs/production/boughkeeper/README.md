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
72 poses facing right, then 72 facing left. Each cell is 104 × 88.
On the 60 Hz clock, play these tags with suffixes `_right` or `_left`.

| Clip | Poses | Ticks per pose | Playback |
|---|---:|---:|---|
| Idle | 12 | 12 | Loop while pruning |
| Patrol | 16 | 6 | Move 2 px per pose along the limb |
| Turn | 11 | 3 | Start in the named direction and finish reversed |
| Pursuit | 16 | 3 | Same distance per pose at twice the speed |
| Hurt | 7 | 3 | Recoil against the fixed hooks and recover |
| Defeat | 10 | 6 | Hold the unlit final pose until removal |

The two resting grips sit at (28, 14) and (76, 14). Each hand holds
its world position for half a stride. The anchor at (52, 81) is the
base of a proposed 38 × 40 px contact area. Leave the shears, globe
and hooks outside it. The library shows 22 px of clearance. In the
crossing study the limb rises another 51 px when unloaded. The player
can watch in safety at either bank. The retreat button turns the runner
back before passing the machine. Contact interrupts the attempt and
returns the player to cover. The study has no combat or rewards.

### Sound plan

Keep the movement audible above the falls without masking hits.
The branch creaks once on loading. Alternate two light brass clicks on
hook plants at patrol poses 1 and 9. Thin these out during pursuit.
Leaves shake once on release. Keep pruning and turns quiet.
On hurt, try a short shell tap with a glass slosh. On defeat, let a
ratchet slow as the eye goes dark. These are proposals for listening
tests after visual review. No audio files are bound.

### Reproduce the review

From the repository root with the art environment active, set
`PIXELAITE_PX` to the main checkout's `tools/pixelaite/px/px.lua`
when running in a worktree.

```sh
python3 docs/production/boughkeeper/review.py > /tmp/boughkeeper-crossing.html
tools/art/review monsters --check
```

Open the export at native size. Starting from Reset, run immediately
to see contact. Wait for the branch to rise to cross safely. Try retreat
and repeat from the opposite bank. Compare the hooks and contact box at
half speed. In the Monster Library, inspect both facings and the power
down pose. Before integration, test the crossing and return on controller
with first-time players, first muted and then with sound.
