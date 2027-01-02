# Character portrait

`Figure(pair, look)` draws the player for the Attributes panel. Use the same
pair order as `charscreen.Figures` and place the 192 × 208 image at (72, 76)
on the 640 × 360 screen. Rebuild the texture when the look or pairing changes.

The [guard](../../docs/art/studies/character-guard/),
[dual blades](../../docs/art/studies/character-dual/) and
[staff](../../docs/art/studies/character-staff/) studies supply the stances,
equipment and original outfit. The zero-value look reproduces those three
drawings pixel for pixel. `details.lua` draws a broader vest and mantle, jaws,
expressions and hairstyles in guard coordinates. The staff pose moves those
layers with the eye from (125, 24) to (118, 19). Both boot contacts stay put.

`pack.py` runs the Lua through the game's Pixelaite runner, checks the source
drawings against the approved PNGs and groups the cels into `layers.png`.
The strip holds 18 layers. The render uses seven per figure. Dyes apply by
material so the cape can change colour independently of the shield and vial.

From a worktree under `.worktrees/`, verify the result with

```sh
../../.venv/bin/python internal/portrait/pack.py --check
go test ./internal/portrait
```

Omit `--check` to rebuild the strip.
