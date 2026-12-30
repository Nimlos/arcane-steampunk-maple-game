# Ten on the frontier

These are private, playable animation and sound studies for one batch review.
The [roster](roster.json) connects ten forms to the [continent atlas](../../world-map/regions.md).
The first five fill the remaining Wave 1 roles after Boughkeeper and Veilwing.
The other five explore the outer shores, canyon, uplands and inland sea.
Sunspot belongs to the existing Lantern Moth species. The other nine are new.

Each form has a record one directory up. See its ecology, library comparison,
reaction to player contact and suggested habitat there. The proposed attacks,
contact areas and timing are for evaluating readability. No hunting ground
has been stocked. Levels, combat values, rewards and exact locations remain open.

## Review

Open a card to watch the Traveller provoke a pursuit, evade the attack and
counter. Try dodge accepts Space or the button during the 700 ms warning and
commitment. An early press queues the movement. This evaluates one readable
cue, with a scripted hit or miss. It does not simulate game collision, damage
or invulnerability. The viewer can play individual clips, change facing,
inspect the proposed contact area, scrub or enlarge the painting. Arrow keys
move between forms. Replay alternates attack takes.

| Region | Form | Watch for |
|---|---|---|
| N08 H2 | Podskip | Cheeks load before a low seed shot |
| N02 | Siltstilt | The neck folds as rake teeth spread |
| N09 | Sunspot Lantern Moth | Gold eyespots open into a cloud |
| N08 H3 | Poolcurl | A coiled frond lashes the far bank |
| N08 H5 | Pennantback | Tail flag falls before the charge |
| N01 | Wrackpaw | A kelp ribbon unrolls from the paw |
| N07 | Slingray | The winch gathers slack before the load drops |
| N06 | Archmender | The driver pulls back to fire a rivet |
| N10 | Moorjaw | Opposing bucket jaws reveal the mana tank |
| N14 | Kilnback | Plates fan out and lock into a rolling shell |

## Art and sound

The study sprites and ten backgrounds are original Pixelaite drawings under
`docs/art/studies/`. The host supplies displacement, spray, dust, projectiles
and shadows. Patrol and pursuit advance 4 px per pose. Turn starts facing the
named direction. Attack poses 1–5 warn, 6–7 commit, 8 releases and 9–12 recover.
Hold the last defeat pose. Each full-size painting is a concept reference made
with built-in Imagegen using the creature's first pose and the Boughkeeper
painting as references. The game uses neither the paintings nor this host.

Each attack has two 1.2 s mono takes with the same 700 ms release, a peak
ceiling of −7 dBFS and an energy ceiling based on the preferred Boughkeeper
mix. The shared mixer combines synthesis with
[Kenney CC0 recordings](../../../../tools/audio/combat/foley/README.md).
The guide plays one encounter at a time at a fixed listening distance.
A miss still plays the release. Only a hit triggers the Traveller's damage
cue. Pause, scrubbing and changing study stop the active sounds. Movement
and reactions reuse material from the two pilots, the game and two new
shared reactions. Idle and turn stay quiet.

## Rebuild from the worktree root

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
batch=docs/production/monster-library/frontier
python3 "$batch/render.py"
../../.venv/bin/python "$batch/review.py" > /tmp/frontier-ten.html
tools/art/review monsters --check
```

Re-render an edited drawing with `tools/art/art.py study` before rebuilding.
Keep the generated standalone HTML outside the repository.
