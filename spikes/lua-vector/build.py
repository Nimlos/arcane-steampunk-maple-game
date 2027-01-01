"""Run trusted local study scripts with an SVG canvas and build an offline comparison."""
import argparse
import base64
import collections
import gzip
import json
from pathlib import Path
import sys
import time

from PIL import Image
from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / 'tools/art'))
from artkit.context import ArtContext
from artkit.lua import lua_to_py, runtime

CTX = ArtContext.from_env(ROOT)
HERO = 'docs/art/studies/traveller-refinish/traveller.png'
ROOMS = {'orchard': (640, 264), 'sluice': (320, 287)}


def replace_between(src, start, end, body):
    i = src.index(start)
    return src[:i] + body + '\n' + src[src.index(end, i + len(start)):]


def adapt(path, src):
    # Work on in-memory copies. Each hook is deliberately tied to a known
    # source section so a changed upstream script fails visibly.
    if path.parent.name == 'expedition-bellfruit':
        src = replace_between(src, 'local function branch(', 'local function pendant(',
                              (HERE / 'branches.lua').read_text())
    if path.parent.name == 'caelbridge-escapement':
        src = replace_between(src, '  for y=-8,8 do', '  for side=-1,1,2 do',
                              (HERE / 'wheel.lua').read_text())
    if path.stem == 'iris':
        src = replace_between(src, 'local function block(', 'local function pier(',
                              (HERE / 'blocks.lua').read_text())
        src = replace_between(src, 'local function arch(', 'arch(314,',
                              'local function arch(x,y,r,w) vault(x,y,r,w,13,false) end')
        src = replace_between(src, 'for y=1,207 do', 'for side=-1,1,2 do',
                              'vault(cx,cy,101,42,20,true)')
        src = replace_between(src, 'for y=44,161 do', 'local function gilt(',
                              (HERE / 'blade.lua').read_text())
    if path.stem == 'orchard-bank':
        src = replace_between(src, 'local function tuft(', 'local function stone(',
                              (HERE / 'bank.lua').read_text())
        src = replace_between(src, 'local function root(', 'local function rim(',
                              (HERE / 'roots.lua').read_text())
    if path.stem == 'water-surface':
        src = replace_between(src, ' for y=0,259 do', ' -- Reflected cloud',
                              (HERE / 'water.lua').read_text())
    if path.stem == 'violet-current':
        src = replace_between(src, 'local halo=', 'local ripples=', (HERE / 'current.lua').read_text())
        src = replace_between(src, '  local core=', 'end\ndraw(1,0)', '')
    if path.stem == 'sun':
        src = replace_between(src, 'for y=32,255 do', 'return s', """
for _,b in ipairs(bands) do
  for i=1,5 do
    local x=179+182*(.45+b[1]/110)
    local w=b[2]*1.65*(6-i)/5
    c:poly({{179,31},{x-w,213},{x+w,213}},'light'..math.max(1,b[3]//6))
  end
end""")
    return src


def read(name, refined):
    path = (ROOT / name).with_suffix('.lua')
    lua = runtime(CTX)
    lua.execute((HERE / 'record.lua').read_text())
    src = path.read_text()
    if refined:
        lua.execute((HERE / 'stamps.lua').read_text())
        src = adapt(path, src)
    sprite = lua.execute(src)
    with Image.open(ROOT / name) as image:
        assert image.size == (sprite.w * len(sprite.frames), sprite.h), name
    return sprite


def select(sprite, animation):
    if animation is None:
        assert len(sprite.frames) == 1
        return 1
    tag = animation.get('tag')
    start, end = 1, len(sprite.frames)
    if tag:
        item, = (t for t in lua_to_py(sprite.tags) if t['name'] == tag)
        start, end = item['from'], item['to']
    times = [sprite.frames[i].duration for i in range(start, end + 1)]
    ms = animation.get('offsetMs', 0) % sum(times)
    for i, duration in enumerate(times, start):
        if ms < duration:
            return i
        ms -= duration


def svg(body, w=640, h=360, scale=3):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w*scale}" height="{h*scale}" '
            f'viewBox="0 0 {w} {h}">{body}</svg>')


def b64(data):
    return base64.b64encode(data).decode()


def compress(data):
    return b64(gzip.compress(data.encode(), compresslevel=6, mtime=0))


def grounds(out, refined):
    mode = 'refined' if refined else 'direct'
    groups = collections.defaultdict(list)
    for room, (cam, _) in ROOMS.items():
        scene = json.loads((ROOT / f'docs/art/scenes/expedition-{room}/scene.json').read_text())
        for i, layer in enumerate(scene['layers']):
            assert not layer.keys() - {'image', 'x', 'y', 'id', 'animation', 'parallax'}
            x = layer['x'] - round(cam * layer.get('parallax', 100) / 100)
            groups[layer['image']].append((room, i, x, layer['y'], layer.get('animation')))
    images, layers = {}, {r: {} for r in ROOMS}
    for name, placements in groups.items():
        s = read(name, refined)
        for room, i, x, y, anim in placements:
            f = select(s, anim)
            if x >= 640 or x + s.w <= 0:
                continue
            body, count, dots = s.svg(s, f, f'l{i}-')
            layers[room][i] = (f'<svg x="{x}" y="{y}" width="{s.w}" height="{s.h}" '
                               f'overflow="hidden">{body}</svg>')
            if not refined:
                images[name] = b64((ROOT / name).read_bytes())
                out[room]['placements'].append([i, name, (f-1)*s.w, s.w, s.h, x, y])
            print(mode, room, name.split('/')[-1], count, dots, flush=True)
        del s
    for room, items in layers.items():
        body = ''.join(items[i] for i in sorted(items))
        out[room][mode] = svg(body)
    return images


def character(out, refined):
    mode = 'refined' if refined else 'direct'
    s = read(HERO, refined)
    tag, = (t for t in lua_to_py(s.tags) if t['name'] == 'Idle')
    assert tag['from'] == 1 and (s.w, s.h) == (64, 64)
    out['ms'] = [s.frames[i].duration for i in range(1, tag['to'] + 1)]
    out[mode] = [s.svg(s, i, 't')[0] for i in range(1, tag['to'] + 1)]


def bake(tab, data):
    return tab.evaluate("""async ({width,height,images,layers}) => {
      const canvas = document.createElement('canvas');
      canvas.width=width; canvas.height=height;
      const ctx=canvas.getContext('2d');
      const sources = {};
      await Promise.all(Object.entries(images).map(async ([name,url])=>{
        const img=new Image(); img.src=url; await img.decode(); sources[name]=img;
      }));
      for(const [,name,sx,w,h,x,y] of layers) ctx.drawImage(sources[name],sx,0,w,h,x,y,w,h);
      return canvas.toDataURL();
    }""", data)


def bake_svg(tab, source, w, h):
    return bake(tab, dict(width=w, height=h, images={'svg': 'data:image/svg+xml;base64,' + b64(source.encode())},
                          layers=[[0, 'svg', 0, w, h, 0, 0]]))


def build(dest):
    dest.mkdir(exist_ok=True, parents=True)
    data = {room: dict(x=x, placements=[]) for room, (_, x) in ROOMS.items()}
    hero = data['hero'] = {}
    images = grounds(data, False)
    character(hero, False)
    grounds(data, True)
    character(hero, True)
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        tab = browser.new_page()
        for room in ROOMS:
            entry = data[room]
            layers = sorted(entry.pop('placements'))
            entry['pixel'] = bake(tab, dict(width=640, height=360, layers=layers,
                images={k:'data:image/png;base64,'+images[k] for _,k,*_ in layers}))
        hero['pixel'] = bake(tab, dict(width=64*len(hero['ms']), height=64,
            images={'hero': 'data:image/png;base64,'+b64((ROOT / HERO).read_bytes())},
            layers=[[0,'hero',0,64*len(hero['ms']),64,0,0]]))
        for mode in ('direct', 'refined'):
            for room in ROOMS:
                entry = data[room]
                source = entry[mode]
                start = time.perf_counter()
                entry[mode] = bake_svg(tab, source, 1920, 1080)
                print(room, mode, 'bake (s)', round(time.perf_counter()-start, 3))
                full = source[:-6] + f'<svg x="{entry["x"]-32}" y="200" width="64" height="64">' + hero[mode][0] + '</svg></svg>'
                (dest / f'{room}-{mode}.svg').write_text(full)
                if mode == 'refined':
                    entry['download'] = compress(full)
            (dest / f'traveller-{mode}.svg').write_text(svg(hero[mode][0], 64, 64, 8))
            cells = ''.join(f'<svg x="{64*i}" width="64" height="64">{cell}</svg>'
                            for i, cell in enumerate(hero[mode]))
            w = 64*len(hero['ms'])
            hero[mode] = bake_svg(tab, svg(cells, w, 64, 8), w*8, 512)
        browser.close()
    hero['download'] = compress((dest / 'traveller-refined.svg').read_text())
    (dest/'data.json').write_text(json.dumps(data, separators=(',', ':')))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('dest', type=Path)
    parser.add_argument('--page-only', action='store_true')
    args = parser.parse_args()
    if not args.page_only:
        build(args.dest)
    page = (HERE / 'review.html').read_text().replace('/*DATA*/', (args.dest/'data.json').read_text())
    (args.dest/'index.html').write_text(page)
