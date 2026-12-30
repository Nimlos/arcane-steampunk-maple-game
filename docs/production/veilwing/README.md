# Veilwing · Waterfall forest

Draft for the second crossing in the [area brief](../waterfall-forest/brief.md).
The [design sheet](../monster-library/veilwing.json) keeps the proposed
behaviour, habitat, cues and open tuning together. The cliff flier tests a
different choice from the [Boughkeeper](../boughkeeper/). Wait in the
shadow of the rock, then cross the open ledge while the bird banks high.

## Art and animation

The [painted portrait](portrait-v1.png) uses the side pose and the approved
Boughkeeper illustration as references. Both the portrait and
[animation](../../art/studies/veilwing/veilwing.lua) await owner review.
Read the [strip](../../art/studies/veilwing/veilwing.png) in table order,
right then left for each action. Each cell is 128 × 112. Timing uses 60 Hz
ticks rounded to cumulative milliseconds. The breast sits at (64, 60).
The contact area is 28 × 18, centred horizontally above (64, 68).
Leave the long tail and wing tips clear.

| Clip | Poses per facing | Ticks per pose | Direction |
|---|---:|---|---|
| Idle | 10 | 4 | Hover high at the end of a pass |
| Patrol | 14 | First eight 4, last six 8 | Downstroke into a glide |
| Turn | 6 | 5 | Reverse halfway through |
| Pursuit | 8 | 3 | Beat rapidly after a surviving hit |
| Hurt | 5 | 3 | Close eyes and fold the near wing |
| Defeat | 7 | 6 | Host supplies the fall as the wings fold |
| Dive | 12 | 6 | Show the crest, tuck, rake and brake |

## Encounter and sound

The [temporary cliff](../../art/studies/veilwing-ledge/ledge.lua) has a floor
at y 266 and shelters ending at x 138 and starting at x 502. A pass crosses
244 px in two patrol cycles. Loose stones start 40 ms into the pass. A shadow
follows at 200 ms, before the breast descends to 40 px above the floor.
Hover for six idle cycles, turn and repeat. Keep the two patrols independent.

The [original effects](audio/) include three downbeats, two gravel warnings,
two surviving reactions, two defeat calls and two dives. The falls loop and
the Traveller's effects are shared with the mist review. Duck the spray for
stones and jacket contact. Keep glides and turns quiet. A hit that kills
replaces the startled chirrup with a failing call. Let the falling feathers
trail off without inventing a landing.

The revised [listening takes](weight/) give the wingbeat a broader push
of air. The bird's own voice adds a lower rasp under the dive warning.
The [CC0 snow recordings](../../../tools/audio/combat/foley/README.md)
supply friction between feathers. The shared renderer matches each
gesture to its original duration and K-weighted level. The cliff stones
keep their original sound. This mix awaits listening feedback.

On a deliberate dive, open the beak and cry, tuck at 500 ms and reach with
the talons from 700 to 900 ms. Try one rake within x +4 to +27 and y +15
to +23 relative to the breast, mirrored for left. Recover for 300 ms.
This move is a proposal after provocation. The preview scripts the choices
to compare the warning, an interruption and the sound on a miss.

## Review

[Build the shared review](../boughkeeper/README.md#reproduce-the-review)
and choose **Veilwing**. Run at 2 s for a safe trip or at 6.65 s from
the left for contact. Repeat from the opposite lip with the next pass.
Compare **Talon Dive** with each response and inspect the clips in the
library. Test the crossing with and without falls and a nearby fight.
The browser study leaves actual combat, controller testing, habitat mix,
fixed level, rewards and game placement open.
