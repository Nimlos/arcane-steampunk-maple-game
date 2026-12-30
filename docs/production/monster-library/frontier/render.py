"""Render one or all frontier cues from the project recordings and synthesis."""
import math
import runpy
import struct
import sys
import wave
from pathlib import Path

HERE = Path(__file__).resolve().parent
PRODUCTION = HERE.parents[1]
MIX = runpy.run_path(str(PRODUCTION / 'boughkeeper/weight/match.py'))
FOLEY = MIX['FOLEY']


def texture(name):
    return MIX['normalized'](MIX['read'](FOLEY / f'{name}.wav'))


def render(folder, cue, length, peak, reference, save=True):
    make = runpy.run_path(str(folder / f'{cue}.py'))['render']
    for take in (1, 2):
        args = (take, texture('impactPlank_medium_001'), texture(f'footstep_snow_00{take-1}'))
        raw = make(*args)
        if len(raw) != round(length*44.1) or not all(map(math.isfinite, raw)):
            raise ValueError(f'{folder.name} {cue} duration or samples')
        if raw != make(*args):
            raise ValueError('inconsistent render')
        dc = sum(raw) / len(raw)
        dry = [(v-dc)*min(1, i/16, (len(raw)-1-i)/220) for i, v in enumerate(raw)]
        # Keep the peak ceiling even when an effect has a very brief impact.
        gain = min(10**(peak/20) / max(map(abs, dry)),
                   math.sqrt(MIX['energy'](reference) / MIX['energy'](dry)))
        pcm = [round(x*gain*32767) for x in dry]
        db = 20*math.log10(max(map(abs, pcm))/32767)
        print(f'{folder.name} {cue}-{take} {length} ms {db:.1f} dBFS')
        if save:
            with wave.open(str(folder / f'{cue}-{take}.wav'), 'wb') as w:
                w.setparams((1, 2, 44100, 0, 'NONE', ''))
                w.writeframes(struct.pack(f'<{len(pcm)}h', *pcm))


if __name__ == '__main__':
    import json
    selection = sys.argv[1:]
    folder = HERE
    batches = ('--shore', '--ridge', '--orchard', '--thaw', '--strand',
               '--basalt', '--gale', '--mist', '--reef', '--foragers')
    if selection and selection[0] in batches:
        folder = HERE.parent / selection.pop(0)[2:]
    ids = json.loads((folder / 'roster.json').read_text())
    for name in (selection or ids):
        if name not in ids:
            raise ValueError(name)
        ref = MIX['read'](PRODUCTION / 'boughkeeper/weight/strike-1.wav')
        render(PRODUCTION / name, 'attack', 1200, -7, ref)
    if folder.name == 'shore' and not selection:
        render(folder, 'lapping', 200, -13, MIX['read'](PRODUCTION / 'veilwing/weight/wing-1.wav'))
        render(folder, 'splash', 800, -7, MIX['read'](PRODUCTION / 'veilwing/weight/defeat-1.wav'))
    if not sys.argv[1:]:
        for cue, length, peak, ref in [('flinch', 250, -8, 'hurt'), ('collapse', 800, -7, 'defeat')]:
            render(HERE, cue, length, peak, MIX['read'](PRODUCTION / f'boughkeeper/weight/{ref}-1.wav'))
