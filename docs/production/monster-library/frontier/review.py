"""One private offline review of the ten studies. See README.md."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tools/art'))

import gallery
import monsters
from artkit.context import ArtContext


def export():
    ctx = ArtContext.from_env(ROOT)
    ids = json.loads((HERE / 'roster.json').read_text())
    forms = {f['id']: f for f in monsters.package(ctx)['forms']}
    studies = ROOT / 'docs/art/studies'
    route = gallery.entry(ctx, 'Studies', studies / 'frontier-routes/routes.png')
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
        sheet, = f['sheets']
        scene, = scenes[key]['original']['frames']
        sounds = {name: add(path) for name, path in f['sounds'].items()}
        sounds['alternate'] = add(f'docs/production/{key}/attack-2.wav')
        batch.append(dict(**item, **brief, sheet=sheet, scene=scene, sounds=sounds,
                          ecology=f['notes']['Ecology'], tip=f['notes']['Read at 1×']))
    shared = {name: add(f'cmd/game/sounds/shell/{name}-1.wav') for name in ('contact','swing')}
    payload = dict(batch=batch, scenes=route['image'], hero=hero['image'], audio=audio,
                   shared=shared, player={k: v['original'] for k, v in monsters.clips_for(hero).items()})
    page = (HERE / 'guide.html').read_text().replace('/*STAGE*/', (HERE / 'stage.js').read_text())
    return page.replace('/*DATA*/', json.dumps(payload, ensure_ascii=False).replace('<', '\\u003c'))


if __name__ == '__main__':
    print(export())
