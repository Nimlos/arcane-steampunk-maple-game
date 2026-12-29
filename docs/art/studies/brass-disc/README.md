# Brass Disc

The [combat study](../../../../spikes/02-combat/README.md) asks players
to guide a return throw past a second creature. The brass rim marks the
live disc. Two lugs spin around a violet bead. On the way back they open
into hooks, so the change reads with the trail off.

[Pixelaite source](disc.lua) · [strip](disc.png) · [frame selection](disc.go)

Each cel measures 20 × 20 pixels. The wheel fills the central 16 × 16,
matching the size of its square collision box. Hold each rotor drawing for
two ticks. Reverse the order for leftward travel to keep the light above
the left edge. Draw the trail under the wheel and the hit flashes above it.

| Cels, starting at 1 | Placement |
| --- | --- |
| 1–8 | Follow the knuckles on ticks 0–7. On tick 8 use the simulated centre through the turn. |
| 9–16 | Follow the returning disc until it is caught or blocked. |
| 17–18 and 19–20 | The last two world positions, first for the outbound pass, then for the return. |

Clear the trail at the turn and on removal. Personal effects control its
opacity. At zero, the wheel and each confirmed impact stay visible.

Rebuild and test in a worktree under `.worktrees/`.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/brass-disc/disc.lua
go test ./docs/art/studies/brass-disc
```
