# Dewclaw texture sources

These are excerpts of [Kenney’s Impact Sounds 1.0](https://kenney.nl/assets/impact-sounds)
(Kenney Vleugels), released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
Retrieved on 22 December 2026 from the
[CC0 Sounds mirror](https://github.com/rowink/CC0-Sounds-Web/tree/main/public/sounds/kenney_impactsounds/Audio).

| Source | Frames kept from start | SHA-256 of source Ogg |
| --- | ---: | --- |
| `footstep_snow_000.ogg` | 7,938 | `c05fa4a9dc9a7aabc04996466fb589537e49af76de9998d8f9e6270ec92dcef7` |
| `footstep_snow_001.ogg` | 7,938 | `980fb9a1c9227aed7995067b0357f373053337f2416316db8ea0438418542fb4` |
| `impactPlank_medium_001.ogg` | 5,292 | `d7c304319f8beac616231b62041fa8da74045b62d7155965516efb9b19303df4` |

Decoded with libsndfile as float at the original 44,100 Hz. Averaged the
channels, kept the frames above and rounded each sample times 32,767 to
signed 16-bit little-endian PCM. The WAVs here are the inputs for
[the shell layers](../shell.py). Rebuilding the study works offline.

Use the loose crunch for claw friction and the wood for a short shell
resonance. The renderer varies the offset and speed, cuts low frequencies,
fades both edges and mixes these textures into each synthesized gesture.
Only the finished gestures need to load for play.
