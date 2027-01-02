"""Pack the Character portrait layers from the original three equipment poses."""
import argparse
import json
import os
from pathlib import Path
import sys

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "tools/art"))
from artkit.context import ArtContext
from artkit.images import composite, layer_frames, same_pixels, strip
from artkit.lua import run_sprite

SIZE = (192, 208)


def stack(layers, *names):
    return composite([layers], names, 1, SIZE)[0]


def pack(ctx):
    poses, arms, legs = [], [], []
    for name in ("guard", "dual", "staff"):
        src = ROOT / f"docs/art/studies/character-{name}/{name}.lua"
        meta = json.loads(src.with_suffix(".json").read_text())
        data = run_sprite(ctx, src, seed=1)
        layers = layer_frames(data)
        names = list(layers)
        if names != meta["layersBackToFront"] or len(data["frames"]) != 1:
            raise ValueError(f"{name} pose changed")
        with Image.open(src.with_suffix(".png")) as reference:
            if not same_pixels(stack(layers, *names), reference):
                raise ValueError(f"{name} source differs from its approved drawing")
        poses.append(layers)
        legs.append(stack(layers, *names[:names.index("Tunic and vest")]))
        arms.append(stack(layers, *names[names.index("Mantle and collar")+1:]))
    if not same_pixels(legs[0], legs[1]):
        raise ValueError("The sword poses no longer share a stance")

    # The upper body moves as a unit in the staff pose. Figure places it
    # at the eye from staff.json. The two stances keep their own lower half.
    base = poses[0]
    extra = layer_frames(run_sprite(ctx, HERE / "details.lua", seed=1))
    layers = {**base, **extra}
    waist = ("Belt", "Satchel", "Vial")
    return strip([
        legs[0], legs[2],
        stack(layers, "Tunic and vest", *waist), stack(layers, "Broad vest", *waist),
        stack(layers, "Head"), stack(layers, "Square jaw"),
        stack(layers, "Eye"), stack(layers, "Set jaw"),
        stack(layers, "Smile"), stack(layers, "Beard"),
        stack(layers, "Ponytail", "Swept fringe"), stack(layers, "Crop"), stack(layers, "Curls"),
        stack(layers, "Mantle and collar"), stack(layers, "Broad mantle"),
        *arms,
    ])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    px = Path("tools/pixelaite/px/px.lua")
    if not (ROOT / px).exists():
        os.environ.setdefault("PIXELAITE_PX", str(ROOT.parents[1] / px))
    sheet = pack(ArtContext.from_env(ROOT))
    path = HERE / "layers.png"
    if args.check:
        with Image.open(path) as previous:
            if not same_pixels(sheet, previous):
                raise SystemExit("Rebuild the Character portrait with pack.py")
    else:
        sheet.save(path)


if __name__ == "__main__":
    main()
