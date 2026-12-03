"""Export native pixelaite foreground layers and a camera preview."""
import argparse
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
VIEW_SIZE = (640, 360)
LAYERS = ("structures", "terrain", "overhangs")
sys.path.insert(0, str(ROOT / "tools/art"))

from artkit.context import ArtContext
from artkit.images import layer_frames
from artkit.lua import ArtError, run_sprite


def render(args: argparse.Namespace) -> None:
    data = run_sprite(ArtContext.from_env(ROOT), args.source)
    names = [name for name in data["layers"] if name != "_frame"]
    if len(data["frames"]) != 1 or not names or names != [name for name in LAYERS if name in names]:
        raise ValueError("Draw one frame with structures, terrain or overhangs in that order.")
    layers = {name: frames[0] for name, frames in layer_frames(data).items()}
    for name, image in layers.items():
        if image.getbbox() is None:
            raise ValueError(f"Draw at least one visible pixel on the {name} layer.")

    x, y = args.view
    if not (0 <= x < data["w"] and 0 <= y < data["h"]):
        raise ValueError("The camera origin must be inside the foreground canvas.")
    width, height = VIEW_SIZE
    if args.background:
        with Image.open(args.background) as background:
            if background.size != VIEW_SIZE:
                raise ValueError("Use a 640×360 background preview at the same camera position.")
            preview = background.convert("RGBA")
    else:
        preview = Image.new("RGBA", (min(width, data["w"] - x), min(height, data["h"] - y)))
    view_box = (x, y, x + preview.width, y + preview.height)

    for name in ("structures", "terrain"):
        if name in layers:
            preview.alpha_composite(layers[name].crop(view_box))
    if args.player:
        with Image.open(args.player) as sprite:
            player = sprite.convert("RGBA")
        bounds = player.getbbox()
        if bounds is None:
            raise ValueError("The player sprite must contain visible pixels.")
        player = player.crop(bounds)
        feet_x, feet_y = args.feet
        preview.alpha_composite(player, (feet_x - x - player.width // 2, feet_y - y - player.height))
    if "overhangs" in layers:
        preview.alpha_composite(layers["overhangs"].crop(view_box))

    for name, image in layers.items():
        image.save(args.source.parent / f"{name}.png")
    preview_path = args.source.parent / "preview.png"
    preview.save(preview_path)
    print(preview_path)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--background", type=Path)
    parser.add_argument("--view", type=int, nargs=2, metavar=("X", "Y"), default=(0, 0))
    parser.add_argument("--player", type=Path)
    parser.add_argument("--feet", type=int, nargs=2, metavar=("X", "Y"))
    args = parser.parse_args()
    if (args.player is None) != (args.feet is None):
        parser.error("--player and --feet must be supplied together.")
    try:
        render(args)
    except (ArtError, OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")
