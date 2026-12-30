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
