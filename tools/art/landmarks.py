"""Pack the Set 2 landmark studies for the private desk and world map."""
import argparse
import hashlib
from io import BytesIO
import json
from pathlib import Path
import re

from PIL import Image

import hunts
import scene


def load(root):
    path = root / 'docs/art/plans/set-2.json'
    if not path.exists():
        return {}
    rows = json.loads(path.read_text())
    studies = {s['slug']: s for s in hunts.studies(root) if s.get('batch') == 2}
    registry = json.loads((root / 'docs/art/targets/approved.json').read_text())
    result = {}
    for row in rows:
        slug, key = row['slug'], row['key']
        if slug not in studies or slug in result or not re.fullmatch('[a-z0-9-]+', key):
            raise ValueError(f'Invalid landmark {slug}/{key}')
        target = slug+'-v1'
        painting = scene.png(root, 'docs/art/targets/'+target+'.png')
        if hashlib.sha256(painting).hexdigest() != registry[target]:
            raise ValueError(f'Approved reference changed for {slug}')
        folder = f'docs/art/studies/{slug}-{key}'
        scene.local(root, root / folder / (key+'.lua'))
        scene.local(root, root / folder / 'README.md')
        sprite = scene.png(root, f'{folder}/{key}.png')
        with Image.open(BytesIO(sprite)) as image:
            if list(image.size) != row['size'] or 'A' not in image.getbands():
                raise ValueError(f'Check native size and transparency for {slug}')
        study = studies[slug]
        counts = dict(create=0, adapt=0, reuse=0)
        seen = set()
        for group in row['groups'].values():
            for mode, parts in group.items():
                for part in parts:
                    if (mode, part) in seen:
                        raise ValueError(f'Repeated {mode} input in {slug} · {part}')
                    seen.add((mode, part))
                    counts[mode] += 1
                    if mode != 'create':
                        scene.local(root, root / part)
                        scene.local(root, (root / part).with_suffix('.lua'))
        if sum(counts.values()) != study['count'] or ('create', row['name']) not in seen:
            raise ValueError(f'Check inventory for {slug}')
        result[slug] = dict(row, title=study['title'], floor=study.get('floor', 256),
                            counts=counts, target=target, folder=folder, png=sprite, painting=painting)
    if result.keys() != studies.keys():
        raise ValueError('Every Set 2 ground needs a landmark')
    return result


def inventory(record, epic):
    """Export a single ground for art-plan once the studio has a tracking issue."""
    if type(epic) is not int or epic <= 0:
        raise ValueError('Supply the tracking epic number')
    r = record
    width, height = r['size']
    origins = ' and '.join(f'({x}, {y})' for x, y in r['positions'])
    view = (f"640 × 360 at camera X {(r['view']-1)*640}. Place {width} × {height} at "
            f"{origins} in screen pixels. Hold one frame at {r['parallax']}% parallax. "
            f"Traveller footing at y{r['floor']}.")
    assets = [dict(mode='create', name=r['name'], title=f"{r['title']} · {r['name']}",
                   png=f"{r['folder']}/{r['key']}.png", brief=r['brief'], checks=r['checks'])]
    for group, parts in r['groups'].items():
        for mode, entries in parts.items():
            for item in entries:
                if mode == 'create' and item == r['name']:
                    continue
                if mode == 'reuse':
                    assets.append(dict(mode='reuse', name=f'{group} · {item}', png=item,
                                       brief='Check this candidate for fit in the first assembly.'))
                else:
                    name = f'{group} · {item}'
                    intent = 'Adapt from' if mode == 'adapt' else 'Draw'
                    assets.append(dict(mode='hold', name=name, brief=(
                        f'{intent} {item} after the landmark review and a separate placement brief.')))
    return dict(epic=epic, scene=r['slug'], name=r['title'], target=r['target'],
                view=view, assembly=[r['assembly']], assets=assets)


def page(root):
    rows = []
    for record in load(root).values():
        for key in ('png', 'painting'):
            record[key] = scene.data_url(record[key])
        rows.append(record)
    data = json.dumps(dict(rows=rows, actor=hunts.traveller(root)), ensure_ascii=False)
    return Path(__file__).with_suffix('.html').read_text().replace('/*DATA*/', data.replace('<', '\\u003c'))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('out', type=Path)
    parser.add_argument('--inventory', metavar='GROUND', help='Export one offline art-plan input')
    parser.add_argument('--epic', type=int, help='Existing Art Studio tracking issue for this ground')
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    if args.inventory is None and args.epic is None:
        args.out.write_text(page(root))
    elif args.inventory and args.epic and args.epic > 0 and args.inventory in (studies := load(root)):
        plan = inventory(studies[args.inventory], args.epic)
        args.out.write_text(json.dumps(plan, ensure_ascii=False, indent=2) + '\n')
    else:
        parser.error('Supply both --inventory GROUND and --epic NUMBER for one Set 2 ground')
