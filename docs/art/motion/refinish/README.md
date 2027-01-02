# Traveller in play

The [reviewed Traveller](../../studies/traveller-refinish/) supplies the idle,
walk, run, forward leap, landing and four standing actions. The game still
uses the Spring distance clock, the original combat timings and the same
(32, 56) foot anchor. The profile and Skills demo share the field atlas.
In the motion room G uses the new drawings. A through F retain their
original art for comparison.

From the repository root, with the usual art dependencies installed, run

```sh
.venv/bin/python docs/art/motion/refinish/field.py --check
go test ./internal/travellerview ./internal/travellerframes ./internal/skillscreen
```

Omit `--check` to rebuild the six grids here and
`internal/travellerframes/field.png`. The packer checks the reviewed strip
before writing. It appends the in-place jump, stops and Spring transitions
in `movement.lua` to the study. For interruptions and moving attacks it
uses the joint keys from the [approved motion sources](../play/) with
the same character painter. The layer packer verifies that repeated hand,
torso and mantle poses agree before sharing cells across gaits.

The grid offsets match `internal/travellerview/smooth.go`. Slots reserved
for earlier experiments are transparent on the field sheets. The original
atlas supplies the impact flashes and unused archival tags. The effects,
simulation and historical sheets are unchanged.

## Fit a player's appearance

Run the following from the root of a configured checkout. In a worktree
use `../../.venv/bin/python`. Omit `--check` to rebuild.

```sh
.venv/bin/python docs/art/motion/refinish/fitting.py --check
.venv/bin/python internal/portrait/pack.py --check
go test ./internal/appearance ./internal/avatar ./internal/portrait
```

The [shared head strip](../../studies/player-profile/) uses a fixed eye
and five hair positions. The field painter and the two loan outfits
expose their eye, flinch and hair motion through `FITTING`. During this
export the `broad` layer changes the torso around the same belt and
shoulder pivots. A normal study render keeps its original head and coat.
The [Attributes illustration](../../../../internal/portrait/) has its own
larger layers for the same choices.

`fitting.py` runs the same packing order as `field.py`. Its PNGs under
`internal/avatar/data` are data for the player renderer. Each cel's first
three pixels encode the eye and phase, the left, top and right edges,
then the bottom edge of the area that can change. Red and green hold the
two cuts' ink indices. Blue marks where a head can show through. Foreground
hands, goggles, weapons and effects retain their layer order. Indices
240–243 use the player's skin ramp and 244–248 use the garment dyes.

For another outfit, register the eye in the moving head layer, place any
headgear above it, and keep the weapon and effects out of the cloth ramp.
Test a short cut after the longest style, in both directions. Compare the
grip, contact frame, feet and effect markers to the original. Only the
changed rectangles are uploaded on Apply. The combat clocks, historical
studies and standalone sound comparisons are independent of this choice.
