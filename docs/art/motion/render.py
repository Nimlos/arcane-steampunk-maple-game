"""Rebuild the native motion sheets and moving combat layers."""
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
from artkit.images import composite, layer_frames, same_pixels, strip
from artkit.lua import run_sprite
from artkit.studies import render_study


def painter(data):
    layers = layer_frames(data)
    return lambda order=None: composite([layers], order, len(data["frames"]), (data["w"], data["h"]))


def combat_rows(ctx, script, compose=painter):
    # Export in rows to bound peak Lua memory. No scaling or filtering.
    atlas = Image.new("RGBA", (55 * 64, 50 * 64))
    # For moving attacks, place running or walking legs between the far arm and
    # torso. Keep six cape phases for running and three hip heights
    # for walking.
    # Match the layer offsets in internal/travellerview/smooth.go. Keep
    # every side under 4096 px and all moving combat on one texture.
    columns = 16
    parts = Image.new("RGBA", (columns * 64, 63 * 64))

    def put(index, frame):
        parts.paste(frame, (index % columns * 64, index // columns * 64))

    leg_start = 50 * columns
    palm_folds = leg_start + 108 + 72
    with tempfile.TemporaryDirectory() as tmp:
        row = Path(tmp) / 'combat.lua'
        for i in range(50):
            row.write_text(f"local ROW={i+1}\n" + script)
            draw = compose(run_sprite(ctx, row, seed=1))
            frames = draw()
            atlas.paste(strip(frames), (0, i * 64))
            back = draw(["far arm", "mantle"])
            front = draw(["torso", "head", "bag and vial", "near arm", "collar"])
            # The front has only three belt heights, shared by both gaits.
            # Check every repeated pose before discarding duplicates.
            parts.paste(strip(back[13:19] + [back[j] for j in (1, 2, 5)] +
                              [front[j] for j in (1, 2, 5)]), (0, i * 64))
            for col in range(1, 25):
                phase = (col - 1) % 6
                height = (1, 2, 1, 1, 5, 5) if col <= 12 else (1, 2, 2, 1, 5, 5)
                rear = height[phase] if col <= 12 else 13 + phase
                # The second step of Palm Wave recovery lets the high
                # mantle settle. Preserve these 21 exceptions at the end.
                if 34 <= i < 41 and 19 <= col < 22:
                    k = (i - 34) * 3 + col - 19
                    put(palm_folds + k, back[col])
                    rear = col
                if not (same_pixels(back[col], back[rear]) and same_pixels(front[col], front[height[phase]])):
                    raise ValueError(f"Unexpected combat layer at row {i}, column {col}")

    return atlas, parts


def combat(ctx, source):
    atlas, parts = combat_rows(ctx, source.read_text())

    def put(index, frame):
        parts.paste(frame, (index % 16 * 64, index // 16 * 64))

    leg_start = 50 * 16
    # One drawing per pixel of travel for each gait.
    motion = HERE.parent / "studies/traveller-motion/smooth.lua"
    data = run_sprite(ctx, motion, seed=1)
    tags = {t["name"]: (t["from"], t["to"]) for t in data["tags"]}
    if tags["Run"] != (1, 72) or tags["Walk"] != (73, 108):
        raise ValueError("Unexpected stride order in smooth.lua")
    legs = layer_frames(data)["legs"]
    for i, frame in enumerate(legs[:108]):
        put(leg_start + i, frame)

    spring = run_sprite(ctx, motion.with_name("spring.lua"), seed=1)
    if spring["tags"][0] != {"name": "Run", "from": 1, "to": 72}:
        raise ValueError("Unexpected stride order in spring.lua")
    spring["frames"] = spring["frames"][:72]
    legs = composite([layer_frames(spring)], ["far leg", "near leg"], 72, (64, 64))
    for i, frame in enumerate(legs):
        put(leg_start + 108 + i, frame)
    return atlas, parts


def output(image, target, check):
    if check:
        with Image.open(target) as saved:
            if not same_pixels(image, saved):
                sys.exit(f'Motion sheet differs from its source: {target}')
    else:
        image.save(target)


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
        if source.stem == 'combat':
            image, parts = combat(ctx, source)
            output(parts, source.with_name('combat-layers.png'), args.check)
        else:
            image = render_study(ctx, source)
        output(image, source.with_suffix('.png'), args.check)


if __name__ == '__main__':
    main()
