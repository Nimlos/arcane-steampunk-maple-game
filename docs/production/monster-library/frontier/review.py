"""One private offline review of the ten studies. See README.md."""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tools/art'))

import gallery
import monsters
from artkit.context import ArtContext


def export(series='frontier'):
    ctx = ArtContext.from_env(ROOT)
    ids = json.loads((HERE.parent / series / 'roster.json').read_text())
    forms = {f['id']: f for f in monsters.package(ctx)['forms']}
    studies = ROOT / 'docs/art/studies'
    route = gallery.entry(ctx, 'Studies', studies / f'{series}-routes/routes.png')
    scenes = monsters.clips_for(route)
    hero = gallery.entry(ctx, 'Studies', studies / 'first-crossing-motion/traveller.png')
    audio = {}

    def add(path):
        if path not in audio:
            audio[path] = monsters.encoded((ROOT / path).read_bytes())
        return path

    batch = []
    for key, brief in ids.items():
        f = forms[key]
        item = {field: f[field] for field in ('id', 'name', 'rank', 'anchor', 'lift', 'contact',
                                              'clips', 'portrait', 'habitats')}
        if 'compare' in brief:
            other = forms[brief['compare']]
            if f['speciesId'] != other['speciesId']:
                raise ValueError(f"{key} must be compared with its own family")
            original, = other['sheets']
            item['relative'] = dict(name=other['name'], sheet=original, anchor=other['anchor'],
                                    attack=other['clips']['attack'])
        sheet, = f['sheets']
        scene, = scenes[key]['original']['frames']
        sounds = {name: add(path) for name, path in f['sounds'].items()}
        sounds['alternate'] = add(f'docs/production/{key}/attack-2.wav')
        batch.append(dict(**item, **brief, sheet=sheet, scene=scene, sounds=sounds,
                          ecology=f['notes']['Ecology'], tip=f['notes']['Read at 1×']))
    shared = {name: add(f'cmd/game/sounds/shell/{name}-1.wav') for name in ('contact','swing')}
    payload = dict(series=series, batch=batch, scenes=route['image'], hero=hero['image'], audio=audio,
                   shared=shared, player={k: v['original'] for k, v in monsters.clips_for(hero).items()})
    stage = (HERE / 'stage.js').read_text()
    if series != 'frontier':
        stage += '\n' + (HERE.parent / series / f'{series}.js').read_text()
    page = (HERE / 'guide.html').read_text().replace('/*STAGE*/', stage)
    if series == 'ridge':
        page = page.replace('Vol. 02', 'Vol. 04').replace('Ten on the frontier', 'Above the violet grove')
    elif series == 'shore':
        page = page.replace('Vol. 02', 'Vol. 03').replace('Ten on the frontier', 'From reeds to ice')
    return page.replace('/*DATA*/', json.dumps(payload, ensure_ascii=False).replace('<', '\\u003c'))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument('--shore', dest='series', action='store_const', const='shore',
                       help='build From reeds to ice')
    group.add_argument('--ridge', dest='series', action='store_const', const='ridge',
                       help='build Above the violet grove')
    print(export(parser.parse_args().series or 'frontier'))
