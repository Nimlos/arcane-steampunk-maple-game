"""Make native-scale inspection sheets from gate PNGs, in capture order."""
import argparse
import json
import re
from pathlib import Path

from PIL import Image


def hud(image, x, y):
    """Expedition at spawn, monsters wounded independently. See hud.TestSceneBars."""
    if image.size != (640, 360):
        raise ValueError("the expedition HUD needs a 640x360 scene")
    bars = json.loads(Path(__file__).with_name("spawn-bars.json").read_text())
    for left, top, right, bottom, fill in bars:
        l, t, r, b = left - x, top - y, right - x, bottom - y
        image.paste("#080808", (l, t, r, b))
        image.paste("#3c3c3c", (l+1, t+1, r-1, b-1))
        image.paste("#dc6e64", (l+1, t+1, l+1+fill, b-1))
    image.paste("#969696", (0, 306, 640, 307))
    image.paste("#181818", (0, 307, 640, 360))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("index", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--phase", choices=["stop", "out", "back"], default="stop")
    parser.add_argument("--x", type=int, help="only this camera position")
    parser.add_argument("--hud-y", type=int, help="overlay expedition spawn bars at camera Y")
    parser.add_argument("--crop", type=int, nargs=4, metavar=("X", "Y", "W", "H"))
    parser.add_argument("--follow", type=int, default=0, help="crop parallax percent")
    parser.add_argument("--columns", type=int, default=2)
    parser.add_argument("--rows", type=int, default=3)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    prefix = re.escape(args.index.name.removesuffix("-motion.md"))
    count = 0
    capacity = args.columns * args.rows
    if min(args.columns, args.rows) < 1:
        parser.error("invalid grid")
    for row in args.index.read_text().splitlines()[1:]:
        name = row.split()[1]
        match = re.fullmatch(rf"{prefix}-(?:(out|back)-)?x(\d+)-t(\d+)\.png", name)
        phase, camera, _ = match.groups()
        x = int(camera)
        if (phase or "stop") != args.phase or (args.x is not None and x != args.x):
            continue
        with Image.open(args.index.parent / name) as frame:
            image = frame.convert("RGBA")
        if args.hud_y is not None:
            hud(image, x, args.hud_y)
        if args.crop:
            left, top, width, height = args.crop
            left -= (x * args.follow + 50) // 100
            image = image.crop((left, top, left+width, top+height))
        i = count % capacity
        if not i:
            sheet = Image.new("RGBA", (args.columns * image.width, args.rows * image.height))
            path = args.output / f"{args.phase}-{count//capacity:04}.png"
        sheet.paste(image, (i % args.columns * image.width, i // args.columns * image.height))
        print(path.name, i, name)
        count += 1
        if i == capacity-1:
            sheet.save(path)
    if not count:
        parser.error("no matching captures")
    if count % capacity:
        sheet.save(path)


if __name__ == "__main__":
    main()
