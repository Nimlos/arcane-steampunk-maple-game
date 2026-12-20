"""Rebuild the approved native motion sheets from the repository root."""
import argparse
import os
from pathlib import Path
import sys
import tempfile

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / 'tools/art'))

from artkit.context import ArtContext
from artkit.images import same_pixels
from artkit.studies import render_study


def combat(ctx, source):
    # Export in rows to bound peak Lua memory. No scaling or filtering.
    atlas = Image.new("RGBA", (55 * 64, 50 * 64))
    script = source.read_text()
    with tempfile.TemporaryDirectory() as tmp:
        row = Path(tmp) / 'combat.lua'
        for i in range(50):
            row.write_text(f"local ROW={i+1}\n" + script)
            strip = render_study(ctx, row)
            assert strip.size == (55 * 64, 64)
            atlas.paste(strip, (0, i * 64))
    return atlas


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='compare without writing')
    args = parser.parse_args()
    px = Path('tools/pixelaite/px/px.lua')
    if not (ROOT / px).exists():
        os.environ.setdefault('PIXELAITE_PX', str(ROOT.parents[1] / px))
    ctx = ArtContext.from_env(ROOT)
    sources = [HERE / "play", HERE.parent / "studies/motion-20"]
    for source in sorted(src for folder in sources for src in folder.glob("*.lua")):
        print(source.relative_to(ROOT), flush=True)
        image = combat(ctx, source) if source.stem == 'combat' else render_study(ctx, source)
        target = source.with_suffix('.png')
        if args.check:
            with Image.open(target) as saved:
                if not same_pixels(image, saved):
                    sys.exit(f'Motion sheet differs from its source: {target}')
        else:
            image.save(target)


if __name__ == '__main__':
    main()
