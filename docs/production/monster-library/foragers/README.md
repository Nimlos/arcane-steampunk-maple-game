# Dewclaws & the Dormouse

Each of the three original forms now carries a draft under `study` in
its species record. The library opens on the draft. Choose **Playtest**
on a profile or in the animation studio to see the earlier work and
its approval notes. Both versions use the same ID, contact area,
placements and tuning. The game still uses the playtest assets and rules.

The field guide compares the two patrols at their own speeds. In the
fight the Traveller initiates combat. A surviving enemy pursues and
retaliates. Dodge outcomes, travel, the backgrounds and the demonstration
of a finishing hit are scripted. No map, damage or level change is implied.

| Study | Warning and response | Reach from the planted centre |
| --- | --- | --- |
| Ordinary Dewclaw | Bead flattens. Step back until the claw shuts. | Pincer extends 19 px plus 8 px of travel. |
| Tough Dewclaw | Pincer rises. Vault behind it. | Jaw reaches 47 px plus 5 px of travel. |
| Leaf-tailed Dormouse | Tail folds against the back. Jump over the bite. | Incisors reach 14 px plus 24 px of travel. |

The tall leaf and the heavy pincer extend outside the contact boxes.
The dormouse keeps its third portrait. Its forked leaf and cheek echo
the bitten fruit. The two Dewclaw paintings use the original targets
and Bank Dewclaw painting as references with the built-in image generator.

Each new strip has 55 poses per side. Idle uses 8 × 150 ms, patrol
8 × 100 ms, pursuit 8 × 50 ms, turn 6 × 100 ms, hurt 5 × 50 ms and
defeat 8 × 100 ms. Each attack uses 12 × 100 ms and releases on pose 8.
The host moves the body four pixels per gait pose. Compare this with
the actual playtest speeds before considering integration.

The attack starts with the warning. Give one voice to the current attack
and fade it out on interruption. A miss still plays the release. Only
confirmed damage plays the Traveller's reaction. Replay alternates two
mono 44.1 kHz takes with the [preferred weight](../../../audio/README.md#monster-weight).
The scripts use synthesis and the project's [CC0 textures](../../../../tools/audio/combat/foley/README.md).
The crabs reuse the playtest scuttles and shell reactions. The dormouse
shares footfalls and reactions with Podskip. Check the mix on hardware
and in a crowd before integration.

After rendering the Lua studies, rebuild from the worktree root.

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
viewer=docs/production/monster-library/frontier
python3 "$viewer/render.py" --foragers
../../.venv/bin/python "$viewer/review.py" --foragers > /tmp/foragers.html
tools/art/review monsters --check
```
