"""Check the self-contained page, exercise both rooms, and capture review stills."""
import argparse
import base64
from io import BytesIO
import json
from pathlib import Path
from xml.etree import ElementTree

from PIL import Image
from playwright.sync_api import sync_playwright


def verify(dest, url):
    for subject in ('orchard', 'sluice', 'traveller'):
        for mode in ('direct', 'refined'):
            root = ElementTree.parse(dest / f'{subject}-{mode}.svg')
            tags = {node.tag.split('}')[-1] for node in root.iter()}
            assert 'path' in tags and tags <= {'svg', 'g', 'path', 'clipPath'}, tags

    hero = json.loads((dest/'data.json').read_text())['hero']
    for mode in ('pixel', 'direct', 'refined'):
        raw = base64.b64decode(hero[mode].split(',', 1)[1])
        with Image.open(BytesIO(raw)) as sheet:
            side = sheet.height
            assert sheet.width == len(hero['ms']) * side
            alpha = sheet.getchannel('A')
            for x in range(0, sheet.width, side):
                bounds = alpha.crop((x, 0, x+side, side)).getbbox()
                assert bounds and bounds[3]*64 == 56*side, (mode, x//side, bounds)

    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        page = browser.new_page(viewport=dict(width=1344, height=990), reduced_motion='reduce')
        errors = []
        page.on('pageerror', lambda e: errors.append(str(e)))
        page.on('console', lambda msg: errors.append(msg.text) if msg.type == 'error' else None)
        page.goto(url or (dest/'index.html').as_uri())
        page.wait_for_selector('body[data-ready]')
        assert page.evaluate('data.hero.ms.length===24 && data.hero.ms.every(ms=>ms===100)')

        def download(button, name):
            with page.expect_download() as dl:
                page.locator(button).click()
            assert dl.value.path().read_bytes() == (dest/f'{name}-refined.svg').read_bytes()

        for room in ('orchard', 'sluice'):
            page.locator(f'[data-v={room}]').click()
            for mode in ('pixel', 'direct', 'refined', 'split'):
                page.locator(f'[data-v={mode}]').click()
                page.locator('#plate').screenshot(path=dest/f'{room}-{mode}.png')
            download('#download', room)
            page.locator('[data-v=refined]').click()
            for k in (3, 2, 1):
                page.locator('#size').select_option(str(k))
                assert page.locator('#base').evaluate('c=>[c.width,c.height]') == [640*k, 360*k]
            page.locator('#plate').screenshot(path=dest/f'{room}-native.png')
            page.locator('#size').select_option('0')
        page.locator('.triptych').screenshot(path=dest/'actors.png')
        download('#saveHero', 'traveller')
        page.locator('[data-v=split]').click()
        page.locator('#right').select_option('direct')
        page.locator('#drag').press('ArrowRight')
        assert page.locator('#drag').input_value() == '37'
        page.locator('#play').click()
        seen = page.evaluate('''async () => {
          const seen = new Set();
          const start = performance.now();
          while (performance.now() - start < 6000) {
            seen.add(frame);
            if (frame === 0 && seen.size === 24) break;
            await new Promise(resolve => setTimeout(resolve, 20));
          }
          return [seen.size, frame];
        }''')
        assert seen == [24, 0], seen
        page.set_viewport_size(dict(width=390, height=844))
        page.screenshot(path=dest/'phone.png')
        assert page.evaluate('document.documentElement.scrollWidth') == 390
        assert not errors, errors
        browser.close()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('dest', type=Path)
    parser.add_argument('--url')
    args = parser.parse_args()
    verify(args.dest.resolve(), args.url)
    print('Preview checks passed')
