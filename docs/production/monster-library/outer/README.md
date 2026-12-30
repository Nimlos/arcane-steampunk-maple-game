# The outer coasts

Three field guides take the proposed continent roster from 67 to 97 forms
in 58 species. Fifteen forms start families and fifteen are regional
variants. Nine are machines. Steam Moorjaw, Gustmill and Prunewick are
Tough studies. The remaining 27 are Ordinary. Levels, placements, damage,
rewards and actual collision remain open. See [Beyond the lagoon](../reef/)
for the last five forms on the optional reef route in the 102-form plan.

| Guide | Route | Try this |
| --- | --- | --- |
| [From shell to steam](../basalt/roster.json) | N10, N14 | Read the clam's paired siphons, reach the ledge above a steam vent and dodge a thrown stone. |
| [Under the wind](../gale/roster.json) | N14, N05 | Follow the swing of the rotor and vault over the descending horns. |
| [Through the green fog](../mist/roster.json) | N11, N15 | Watch the glider gather rain, find cover from a cleaning rig and jump a bubble in the reef nursery. |

**Play all ten** runs a 45-second tour. **Try dodge** accepts Space during
the warning. **Compare tells** pairs each variant with its earlier form.
Only the new form plays audio. These encounters use scripted responses,
the [refreshed Traveller](../../../art/studies/traveller-refinish/) and
[15 native backdrops](../../../art/studies/outer-routes/routes.lua).

## Timing and media

Each form has a separate painting, an editable Pixelaite study with
110 frames, and two 1.2-second attack takes. The first five attack
poses show the warning. Poses six and seven commit. Pose eight releases
at 700 ms. The host supplies translation, lift, projectiles and terrain
effects. Muzzle offsets measure forward and up from the lifted anchor.
The delay in each roster is travel time after release. A missed attack
still plays its release. The Traveller's reaction is a separate cue.

The [shared mixer](../frontier/render.py) uses the Boughkeeper reference,
synthesis and [CC0 textures](../../../../tools/audio/combat/foley/README.md).
Movement and reaction cues are shared across families. Audition several
enemies together on target speakers before integrating a form.

## Rebuild

From a worktree with the shared art environment, render edited Lua strips
with the art runner, then rebuild the sound and offline guides.

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
viewer=docs/production/monster-library/frontier
for batch in basalt gale mist; do
  python3 "$viewer/render.py" "--$batch"
  ../../.venv/bin/python "$viewer/review.py" "--$batch" > "/tmp/$batch-ten.html"
done
tools/art/review monsters --check
```
