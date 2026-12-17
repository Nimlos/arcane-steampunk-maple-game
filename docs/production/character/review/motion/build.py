"""Pack the three authored Pixelaite poses and their motion into one offline review."""
import json
import sys
from itertools import groupby
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
sys.path.insert(0, str(ROOT / 'tools/art'))
from artkit.context import ArtContext
from artkit.lua import run_sprite


def drawing(ctx, name):
    """Keep palette indices as runs. The review paints the layers once at load."""
    base = ROOT / 'docs/art/studies' / ('character-' + name) / name
    meta = json.loads(base.with_suffix('.json').read_text())
    data = run_sprite(ctx, base.with_suffix('.lua'), seed=1)
    if (data['layers'] != meta['layersBackToFront'] or
            [data['w'], data['h']] != meta['canvas'] or len(data['frames']) != 1):
        raise ValueError(f'Check {name} layers and geometry against the approved still')
    layers = {}
    for key in data['layers']:
        offset = 0
        runs = []
        for index, group in groupby(data['frames'][0]['cels'][key]):
            count = sum(1 for _ in group)
            if index:
                runs.extend((offset, count, index))
            offset += count
        layers[key] = runs
    return dict(origin=meta['menuOrigin'], size=meta['canvas'], layers=layers,
                colors=[None] + ['#' + bytes(p[k] for k in 'rgba').hex() for p in data['palette']])


def main():
    ctx = ArtContext.from_env(ROOT)
    poses = ['guard', 'dual', 'staff']
    source = (HERE.parent / 'character-120-caelbridge.html').read_text()
    # Share the approved menu frame, review fixtures and static fallback.
    menu = source.split('<script>', 1)[1].split('function portrait(i)', 1)[0]
    controls = source[source.index('function line(str'):source.index(' render();window.ready=true')]
    controls = controls.replace("'New still'", "($('still').checked?'Resting pose':'Idle')")
    page = (HERE / 'player.html').read_text()
    drawings = [drawing(ctx, name) for name in poses]
    scripts = '\n'.join((HERE / (name + '.js')).read_text() for name in poses)
    page = (page.replace('/*MENU*/', menu).replace('/*POSES*/', scripts)
            .replace('/*DRAWINGS*/', json.dumps(drawings, separators=(',', ':')))
            .replace('/*CONTROLS*/', controls))
    (HERE.parent / 'character-120-caelbridge-idles.html').write_text(page)


if __name__ == '__main__':
    main()
