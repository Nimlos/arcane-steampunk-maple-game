# Reedbank listening trial

The game uses the existing Reedbank score and shell responses. The
Machinist's 24 game effects come from the studio recordings and the
Grand Assembly generators. Keep those files and any builds containing
the private excerpts on the studio desktop or private review desk.

For the desktop game, run `python3 spikes/snap-shut/prepare_audio.py --install`
from the checkout root. It checks the three approved exports by digest
without executing HTML, renders the crab and prepares both listening
edits in this ignored sound folder. Pass the folder holding the digest-named
HTML files as a positional argument to use an offline desk backup.
Only the final game effects go into the user's cache under
`beyond-the-aetherline/machinist`. Alternatively, point
`ARCANE_MACHINIST_AUDIO` at a prepared sound directory.

For a private offline game, prepare the files above and run
`python3 tools/play/orchard.py /tmp/Machinist.html --start machinist --private-machinist-audio`.
This explicitly selects the `machiniststudio` build tag. Ordinary game
builds omit the private recordings, even in a prepared checkout.
Use `ARCANE_NO_AUDIO=1` for silent captures of the game.

For the standalone comparison, omit `--install` and run
`go run ./spikes/snap-shut`. It includes both local edits and the score.
Without the prepared sound files it runs silently. `ARCANE_SILENT=1`
also disables sound in the comparison.

## What changes with V

**Previous** uses the edits from Reedbank revisions 1–5. **Revised** is
the default. Both use the same gains, combat timing and playback engine.
The browser uses Web Audio at 48 kHz for both, so Previous compares the
edits only. Use revision 5 to hear the earlier browser playback path.
Native builds use Ebitengine audio at 44.1 kHz.

- **Snap Shut** uses all 700 ms of study XII's air and two moving whistles,
  compressed into the eleven updates before a ranged catch. A close snap
  has two updates of air. The five catches retain their recorded endings
  and rotate in order 1, 4, 2, 5, 3. Switching edits restarts that order.
  Listen for one bite on a pair and air alone on recall.
- **Trade Places** keeps the end of the throw from study II. Subtracting
  the clean swap from the caught swap isolates the shock, so the swap can
  ring out even when the press hits the wheel.
- **Gravity Grenade** fits the full study III lob into eighteen updates.
  An early burst includes a short intake. Near expiry the fuse already
  supplies that sound. Listen for a single burst in either case.
- **Grand Assembly** adds the pressure of the lift and the closing
  pincers in Revised. Previous keeps the shell response alone.
  Both use the same animations and the same strike timing.

**B** toggles the music while leaving shell and damage sounds in the mix.
**M** toggles all audio. See the [listening steps](../README.md#compare-the-sound-edits).

## Grand Assembly

The [attack sound guide](../../../docs/audio/attack-sound-guide.md) gives
the Machinist trapped air and aether. Revision 9 lost weight during the
brace and recoil. The [deployment](../assembly_deploy.py) and
[pincers](../assembly_clamp.py) now sustain moving air through both poses.
Listen for pressure around 250–500 Hz on small speakers. The trial plays
one centred 48 kHz mono 16-bit effect per event at the same 0.72 gain.
A retry, pause, edit change or mute releases active voices.

| Trigger | Length | Peak before gain | Listen for |
| --- | ---: | ---: | --- |
| Committed launch | 400 ms | ≤ −12.5 dBFS | Air rises from the shoulder and bears down as the feet plant at 200 ms. The legs keep loading through 283 ms. Cancelling a hold stays silent. |
| Strike with a catch | 214 ms | −6.5 dBFS | One short crack leads into a sustained squeeze through 133 ms of recoil. |
| Strike on empty air | 142 ms | −13.2 dBFS | The pressure vents without a crack. |

The simulation confirms the strike 25 updates after launch. A double
catch plays one closure. The number of targets never multiplies its level.
Deployments rotate through takes 1, 2, 3. Catches rotate independently
through 1, 3, 2. A miss leaves the next catch intact. Retry with **R**
to hear another take. Changing edits with **V** restarts both sequences.

### Blind comparison with revision 9

Render the current bank first. For the reference, use the three
`fresh-*.wav` assembly effects from revision 9. To recreate them from
the checkout root without touching the current bank, use a temporary folder.

```sh
reference=$(mktemp -d)
git archive b4538f5 spikes/snap-shut/{assembly_deploy,assembly_clamp,trial_pcm}.py | tar -x -C "$reference"
(cd "$reference/spikes/snap-shut" && python3 -c 'from pathlib import Path; import assembly_deploy, assembly_clamp; assembly_deploy.prepare(Path(".")); assembly_clamp.prepare(Path("."))')
python3 spikes/snap-shut/assembly_review.py "$reference/spikes/snap-shut" "$reference/Weight.html"
```

Open `Weight.html` offline. The builder verifies the reference digests
and matches each cue to the quietest take by measuring six repetitions
one second apart. Compare summon and catch separately before revealing
the order. The six-cast exercise compares a fixed new take with two
rotations. Return to the game for music, creature and player responses.
