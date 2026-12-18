"""Fingerprint the approved current/root transition in native gate captures."""
import hashlib
from pathlib import Path
import re
import sys

def column(camera):
    # First opaque willow pixel on row 114, local x82. Match Math.round.
    return 800 + 82 - (camera + 1) // 2


def fingerprint(folder):
    from PIL import Image

    digest = hashlib.sha256()
    count = 0
    for path in sorted(folder.glob("scene-glasswater-station-*.png")):
        match = re.fullmatch(r"scene-glasswater-station-(?:out-|back-)?x(\d+)-t\d+\.png", path.name)
        if not match:
            continue
        edge = column(int(match[1]))
        if not 0 < edge < 640:
            continue
        with Image.open(path) as frame:
            if frame.size != (640, 360):
                raise ValueError(f"unexpected native size for {path.name}")
            pixels = frame.convert("RGBA").crop((edge-1, 114, edge+1, 115))
            digest.update(path.name.encode() + pixels.tobytes())
        count += 1
    return count, digest.hexdigest()


if __name__ == "__main__":
    print(*fingerprint(Path(sys.argv[1])))
