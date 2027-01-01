"""Measure the scope of pixel-specific calls and an untrimmed RGBA8 budget."""
import json
from pathlib import Path
import re

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]


def sources(scene):
    for layer in json.loads(scene.read_text())['layers']:
        yield ROOT / layer['image']


def budget(paths):
    # All frames of these two scenes are used. The three individual
    # Bellfruit tags together occupy the complete strip. Count repeats once.
    total = 0
    for p in paths:
        with Image.open(p) as im:
            total += im.width * im.height * 4
    return tuple(round(total * k*k / 2**20, 2) for k in (1, 2, 3))


if __name__ == '__main__':
    root = ROOT / 'docs/art/scenes'
    scenes = list(root.glob('*/scene.json'))
    images = {p for scene in scenes for p in sources(scene)}
    lua = {p.with_name('sprite.lua') if p.name == 'render.png' else p.with_suffix('.lua') for p in images}
    scripts = [p.read_text() for p in lua if p.is_file()]
    print(len(scenes), 'layouts,', len(images), 'images,', len(scripts), 'paired scripts')
    for ops in ('px|grid', 'poly|ellipse|circle|path|line', 'get|map|shift|mirror|replace|dither|flood', 'outline'):
        print(ops, sum(bool(re.search(r':(?:' + ops + r')\s*\(', src)) for src in scripts))
    rooms = [set(sources(root / f'expedition-{name}/scene.json')) for name in ('orchard', 'sluice')]
    print('Unique landscape strips, MiB at 1x, 2x, 3x')
    for paths in (rooms[0], rooms[1], set.union(*rooms), set.intersection(*rooms)):
        print(len(paths), budget(paths))
    for p in sorted(set.union(*rooms), key=lambda p: -budget([p])[0])[:5]:
        print(p.name, budget([p]))
    # Transparent margins of the three most expensive strips, per frame.
    for stem, width in [('falls', 960), ('violet-current', 960), ('water-surface', 960)]:
        path, = (p for p in set.union(*rooms) if p.stem == stem)
        trimmed = 0
        with Image.open(path) as im:
            alpha = im.convert('RGBA').getchannel('A')
            for x in range(0, im.width, width):
                bounds = alpha.crop((x, 0, x+width, im.height)).getbbox()
                if bounds:
                    left, top, right, bottom = bounds
                    trimmed += (right-left)*(bottom-top)*4
        print(stem, 'trimmed at 3x, MiB', round(trimmed*9/2**20, 2))
