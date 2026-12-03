"""Export a background study using the project's pixelaite runtime and palette."""
import argparse
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
NATIVE_SIZE = (640, 360)
LEGACY_SIZE = (320, 180)
PARALLAX_PERCENT = {"sky": 0, "far": 25, "near": 50}
sys.path.insert(0, str(ROOT / "tools/art"))

from artkit.context import ArtContext
from artkit.images import layer_frames
from artkit.lua import ArtError, run_sprite


def render(source: Path, screens: int = 1, screens_high: int = 1) -> None:
    if screens < 1 or screens_high < 1:
        raise ValueError("Area width and height must each be at least one screen.")
    width, height = NATIVE_SIZE
    travel_x = (screens - 1) * width
    travel_y = (screens_high - 1) * height
    layer_sizes = {
        name: (width + travel_x * percent // 100, height + travel_y * percent // 100)
        for name, percent in PARALLAX_PERCENT.items()
    }

    data = run_sprite(ArtContext.from_env(ROOT), source)
    size = (data["w"], data["h"])
    legacy = screens == screens_high == 1 and size == LEGACY_SIZE
    canvas_size = layer_sizes["near"]
    if len(data["frames"]) != 1 or (size != canvas_size and not legacy):
        raise ValueError(
            f"Draw one frame at {canvas_size[0]}×{canvas_size[1]} "
            f"for an area {screens} screen(s) wide and {screens_high} screen(s) high."
        )
    layers = layer_frames(data)
    if list(layers) != list(PARALLAX_PERCENT):
        raise ValueError("Create the sky, far and near layers in that order.")
    images = {}
    for name, frames in layers.items():
        image = frames[0]
        if legacy:
            image = image.resize(NATIVE_SIZE, Image.Resampling.NEAREST)
        else:
            image = image.crop((0, 0, *layer_sizes[name]))
        alpha = image.getchannel("A").getextrema()
        if name == "sky" and alpha != (255, 255):
            raise ValueError("Fill the first 640×360 pixels of the sky layer.")
        if name != "sky" and (alpha[0] != 0 or alpha[1] == 0):
            raise ValueError(f"Draw the {name} scenery over transparency.")
        images[name] = image

    preview_positions = {"preview": (0, 0)}
    if travel_x or travel_y:
        preview_positions["preview-middle"] = (travel_x // 2, travel_y // 2)
        preview_positions["preview-end"] = (travel_x, travel_y)
    if travel_x and travel_y:
        preview_positions["preview-top-right"] = (travel_x, 0)
        preview_positions["preview-bottom-left"] = (0, travel_y)
    for filename, (camera_x, camera_y) in preview_positions.items():
        preview = Image.new("RGBA", NATIVE_SIZE)
        for name, percent in PARALLAX_PERCENT.items():
            left = camera_x * percent // 100
            top = camera_y * percent // 100
            preview.alpha_composite(images[name].crop((left, top, left + width, top + height)))
        preview.save(source.parent / f"{filename}.png")
    for name, image in images.items():
        image.save(source.parent / f"{name}.png")
    print(source.parent / "preview.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--screens", type=int, default=1, help="Walkable area width in screens.")
    parser.add_argument("--screens-high", type=int, default=1, help="Walkable area height in screens.")
    args = parser.parse_args()
    try:
        render(args.source, args.screens, args.screens_high)
    except (ArtError, OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")
