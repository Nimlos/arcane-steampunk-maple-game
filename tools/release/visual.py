"""Compare native-size release captures. Run in the read-only jobs only."""
from pathlib import Path
import sys

from PIL import Image, ImageChops

FRAMES = ("gameplay.png", "menu.png", "next-tab.png")


def pixels(path):
    with Image.open(path) as image:
        if image.size != (640, 360) or image.format != "PNG":
            raise ValueError(f"Wrong format or resolution: {path}")
        return image.convert("RGB")


def compare(actual, reference=None, tolerance=0):
    failures = []
    frames = []
    for name in FRAMES:
        frame = pixels(actual / name)
        frames.append(frame.tobytes())
        if reference is None:
            continue
        expected = pixels(reference / name)
        delta = ImageChops.difference(frame, expected)
        if max(high for low, high in delta.getextrema()) > tolerance:
            delta.save(actual / ("diff-" + name))
            failures.append(name)
    if len(set(frames)) != len(frames):
        raise ValueError("Expected distinct gameplay, menu and inventory frames")
    if failures:
        raise ValueError(f"Visual mismatch in {', '.join(failures)}")


if __name__ == "__main__":
    compare(Path(sys.argv[1]), Path(sys.argv[2]) if len(sys.argv) > 2 else None)
