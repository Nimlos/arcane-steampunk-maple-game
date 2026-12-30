"""One private offline review of a set of studies. See README.md."""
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


VOLUMES = {
    'foragers': ('Revisited', 'Dewclaws &amp; the Dormouse', 'current'),
    'frontier': ('02', 'Ten on the frontier', 'frontier'),
    'shore': ('03', 'From reeds to ice', 'shore'),
    'ridge': ('04', 'Above the violet grove', 'ridge'),
    'orchard': ('05', 'Fruit on the current', 'current'),
    'thaw': ('06', 'From ice to ochre', 'current'),
    'strand': ('07', 'The old waterline', 'current'),
    'basalt': ('08', 'From shell to steam', 'outer'),
    'gale': ('09', 'Under the wind', 'outer'),
    'mist': ('10', 'Through the green fog', 'outer'),
    'reef': ('11', 'Beyond the lagoon', 'reef'),
}


def export(series='frontier'):
    volume, title, terrain = VOLUMES[series]
    ctx = ArtContext.from_env(ROOT)
    ids = json.loads((HERE.parent / series / 'roster.json').read_text())
    selected = set(ids) | {r['compare'] for r in ids.values() if 'compare' in r}
    forms = {f['id']: f for f in monsters.package(ctx, only=selected)['forms']}
    studies = ROOT / 'docs/art/studies'
    route = gallery.entry(ctx, 'Studies', studies / f'{terrain}-routes/routes.png')
    scenes = monsters.clips_for(route)
    refreshed = terrain in ('outer', 'reef')
    hero_dir = 'traveller-refinish' if refreshed else 'first-crossing-motion'
    hero = gallery.entry(ctx, 'Studies', studies / hero_dir / 'traveller.png')
    audio = {}

    def add(path):
        if path not in audio:
            audio[path] = monsters.encoded((ROOT / path).read_bytes())
        return path

    batch = []
    for key, brief in ids.items():
        original = forms[key]
        f = original.get('study', original)
        item = {field: f[field] for field in ('id', 'name', 'rank', 'anchor', 'lift', 'contact',
                                              'clips', 'portrait', 'habitats')}
        if 'study' in original:
            patrol = original['clips']['patrol']
            index, = {clip['sheet'] for clip in patrol.values()}
            item['relative'] = dict(name='Playtest', anchor=original['anchor'],
                                    sheet=original['sheets'][index], patrol=patrol)
        if 'compare' in brief:
            other = forms[brief['compare']]
            if f['speciesId'] != other['speciesId']:
                raise ValueError(f"{key} must be compared with its own family")
            original, = other['sheets']
            item['relative'] = dict(name=other['name'], sheet=original, anchor=other['anchor'],
                                    attack=other['clips']['attack'])
        sheet, = f['sheets']
        scene, = scenes[brief.get('stage', key)]['original']['frames']
        sounds = {name: add(path) for name, path in f['sounds'].items()}
        sounds['alternate'] = add(f'docs/production/{key}/attack-2.wav')
        batch.append(dict(**item, **brief, sheet=sheet, scene=scene, sounds=sounds,
                          ecology=f['notes']['Ecology'], tip=f['notes']['Read at 1×']))
    shared = {name: add(f'cmd/game/sounds/shell/{name}-1.wav') for name in ('contact','swing')}
    payload = dict(series=series, batch=batch, scenes=route['image'], hero=hero['image'], audio=audio,
                   shared=shared, player={k: v['original'] for k, v in monsters.clips_for(hero).items()})
    stage = (HERE / 'stage.js').read_text()
    if refreshed:
        # The reviewed leap combines ascent and descent on the 60 Hz clock.
        player = payload['player']
        fx = gallery.entry(ctx, 'Studies', studies / 'first-crossing-motion/traveller.png')
        payload['flash'] = fx['image']
        player['impact'] = monsters.clips_for(fx)['impact']['original']
        arc = player['leap']
        for name, section in [('jump', slice(0, 19)), ('fall', slice(19, None))]:
            player[name] = {k: arc[k][section] for k in ('frames', 'ms')}
        stage += '\n' + (HERE.parent / 'current/current.js').read_text()
        stage += '\n' + (HERE.parent / terrain / f'{terrain}.js').read_text()
    elif series == 'foragers':
        payload['fruit'] = monsters.png(studies / 'bellfruit-dormouse/bellfruit.png')
        stage += '\n' + (HERE.parent / series / 'foragers.js').read_text()
    elif series != 'frontier':
        stage += '\n' + (HERE.parent / terrain / f'{terrain}.js').read_text()
    page = (HERE / 'guide.html').read_text().replace('/*STAGE*/', stage)
    revisit = series == 'foragers'
    count = {3: 'three', 5: 'five', 10: 'ten'}[len(batch)]
    labels = dict(title=title, volume=volume if revisit else f'Vol. {volume}',
                  columns=str(min(len(batch), 5)), count=count,
                  seconds=str((4450 * len(batch) + 999) // 1000),
                  comparison='Before &amp; after' if revisit else 'Compare tells',
                  hint=('Use Before &amp; after in the clip menu to compare the original patrol with the new one.'
                        if revisit else 'Pick a portrait to watch a fight or try a dodge.'))
    for key, text in labels.items():
        page = page.replace('{{' + key + '}}', text)
    return page.replace('/*DATA*/', json.dumps(payload, ensure_ascii=False).replace('<', '\\u003c'))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    for series, (_, title, _) in VOLUMES.items():
        group.add_argument('--' + series, dest='series', action='store_const', const=series,
                           help='build ' + title)
    print(export(parser.parse_args().series or 'frontier'))
