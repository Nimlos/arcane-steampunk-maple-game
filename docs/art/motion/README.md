# Approved motion set · 20 December 2026

The owner approved revision 2 against game baseline `0220e98`. [The decision list](choices.json) covers all 83 comparisons. A retains the existing animation, B takes the revision. There are 71 revisions, 10 retained clips and two scene mixes. Use the same retained ivy throughout Glasswater and the same retained koi throughout Meridian.

## Reproduction

Run these commands from the repository root with the usual art dependencies and initialized pixelaite submodule. Omit `--check` to rebuild the native strips. The checksums record this particular delivery, including the offline browser studies.

```sh
.venv/bin/python docs/art/motion/render.py --check
sha256sum -c docs/art/motion/approved.sha256
```

## Drawing contract

Use the existing simulation and 60 Hz clock. Indices below start at zero. Traveller and creature cells are 64 × 64. Keep the existing origin, floor, palette and unfiltered pixel scale.

- Keep stillness and steady relaxed run D. Walk uses 12 distance phases. Stride groups start at 0 (launch), 4 and 8 (turn), 12 and 16 (catch), 20 and 22 (pace change) and 25 (short release). Interrupt on actual movement changes.
- Air uses 18 neutral drawings, 15 travelling drawings and transitions for run, landing turn, immediate jump, steering, head contact, ledge and near-hand approach. Preserve the far-hand lead on the full travelling arc. A landing never delays a jump.
- Combat has 50 rows. Basic starts at 0, Heavy at 11, Palm at 26 and Hurt at 41. Column 0 is stationary. Columns 1–42 follow walk, run, air and landing. Columns 43–54 cover retreat against locked attack facing. Use moving torso timing while the feet travel. Standing Palm releases on tick 8. Keep the existing hit spark and released Palm effect. Heavy uses the revised charge and burst with the existing timing.
- Ordinary Dewclaw has 22 cells per facing. Keep the old patrol. Tough has 32 per facing including patrol. Both distinguish pursuit, hurt and defeat. Hold defeat until respawn.
- Settings uses the approved Wave and Orbit masks and three return drawings. Keep tick 21 and the idle join intact.

Glasswater [assembly](../scenes/glasswater-station/motion.json), Moth, Guard, Splatter, Caelbridge portraits and vessel studies retain their existing preview roles. Meridian uses the [new trunk](../studies/motion-20/trunk.lua) with the existing ferry. The study decisions add no game actions.
