# Shared adventurer profile

The [strip](heads.png) contains 120 right-facing heads, each 24 × 16 px.
For all three outfits, place the eye at local pixel (18, 7) on the actor’s
eye position. The neck meets the collar at (15, 12). Draw the Machinist’s
raised lens above the hair. Mirror the assembled actor for left-facing poses.

## Selecting a cell

Count from zero in the [Lua source](heads.lua) order.

| Input | Values in order |
| --- | --- |
| Body | Female, Male |
| Hair | Ponytail, Crop, Curls |
| Face | Bright, Stern |
| Flinch | Open eye, flinch |
| Lag | −2, −1, 0, 1, 2 |

```text
cell = (((body * 3 + hair) * 2 + face) * 2 + flinch) * 5 + lag + 2
```

Lag moves the loose ends down as it increases. Use the job’s pose timing
and choose the closest lag from the body animation. The 50 ms samples
in each study tag show one sweep from raised to lowered. Select lag 0
for a still preview. For example, cell 2 gives the first Bright ponytail
at rest. Cell 117 gives the second body with Stern curls in a flinch.

## Colour and fit

Replace only these profile colours, from shadow to light.

| Layer | Four source swatches |
| --- | --- |
| Skin | `#834036` `#bf623e` `#f28c54` `#ffc17e` |
| Hair and brows | `#3b2330` `#90323c` `#da5840` `#ff9345` |

Keep the ink, eye, ivory glint and gold tie fixed. Check the loose strand
against the mantle, the lens against the brow and the chin against the
Vanguard’s raised fist. The profile shares one eye position across all
body, hair and face choices.

From a worktree under `.worktrees/`, rebuild and inspect a sweep with

```sh
study=docs/art/studies/player-profile/heads.lua
../../.venv/bin/python ../../tools/art/art.py --root . study "$study"
../../.venv/bin/python ../../tools/art/art.py --root . motion "$study" \
  MaleCurlsSternFlinch --scale 4 --out /tmp/adventurer-flinch.png
```
