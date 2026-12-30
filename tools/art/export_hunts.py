"""Export commissioned hunting grounds outside the checkout and test their native loaders.

    PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" \
      ../../.venv/bin/python tools/art/export_hunts.py --out "$(mktemp -d)" [slug ...]
"""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess

from PIL import Image

import hunts
import scene

ROOT = Path(__file__).resolve().parents[2]


def native_animation(layer, clip):
    """Match the compositor clock using the native clip duration."""
    key = layer["id"]
    anim = layer["animation"]
    frames = len(clip["ms"])
    pace = clip["ms"][0]
    if frames == 120 and pace == 20:
        tag, frame_ms = "FreightLift", 20
    elif frames == 12 and pace in (100, 200, 250):
        tag, frame_ms = "FernCycle", 200
    else:
        raise ValueError(f"{key} has no matching native animation clip")
    with Image.open(ROOT / layer["image"]) as strip:
        if (clip["start"] != 0 or strip.width != frames * clip["width"]
                or clip["ms"] != [pace] * frames or anim.get("travelMs")):
            raise ValueError(f"{key} must use a full uniform strip")
    speed, rem_speed = divmod(anim.get("speed", 100) * frame_ms, pace)
    offset, rem_offset = divmod(anim.get("offsetMs", 0) * frame_ms, pace)
    if rem_speed or rem_offset:
        raise ValueError(f"{key} timing cannot be represented exactly on {tag}")
    return dict(tag=tag, speed=speed, offsetMs=offset)


def check_shelves(item, layers):
    """Match contiguous art spans to the collision tops in the route brief."""
    prefix = "stage" if item["slug"] == "old-waterline" else "shelf"
    spans = {}
    for layer in layers:
        match = re.fullmatch(prefix + r"-(\d+)(?:-[a-z]+)?", layer["id"])
        if not match:
            continue
        if layer.get("parallax", 100) != 100 or "animation" in layer or "motion" in layer:
            raise ValueError(f"{layer['id']} must stay at player depth")
        scale = layer.get("scale", 100)
        with Image.open(ROOT / layer["image"]) as image:
            width = (image.width * scale + 50) // 100
        top = 4 if layer["image"] == "docs/art/studies/fern-route/ledge.png" else 0
        y = layer["y"] + (top * scale + 50) // 100
        spans.setdefault(int(match[1]), []).append((layer["x"], width, y))

    for i, (left, right, y) in enumerate(item["ledges"], 1):
        for x, width, top in spans.pop(i, []):
            if (x, top) != (left, y):
                raise ValueError(f"{prefix}-{i} expected at ({left}, {y}), got ({x}, {top})")
            left += width
        if left != right:
            raise ValueError(f"{prefix}-{i} ends at {left}, expected {right}")
    if spans:
        raise ValueError(f"Extra shelves in {item['slug']}: {list(spans)}")


def export(out, item):
    slug = item["slug"]
    bundle = scene.pack(ROOT, ROOT / "docs/art/scenes" / slug / "scene.json")
    layout = bundle["scene"]
    stops = [640*i for i in range(len(item["stops"]))]
    if (item["scene"] != slug or layout["title"] != item["title"]
            or (layout["width"], layout["height"], layout["cameraStops"]) != (640, 360, stops)):
        raise ValueError(f"Check scene title and camera stops for {slug}")

    check_shelves(item, layout["layers"])
    timings = {}
    for layer in layout["layers"]:
        if not layer["image"].startswith("docs/art/studies/") or layer.get("shadows"):
            raise ValueError(f"Unsupported study layer {layer['id']}")
        if "animation" in layer:
            clip = bundle["clips"][layer["id"]]
            layer["animation"] = native_animation(layer, clip)
            timings[layer["image"]] = clip["ms"][0]

    plan = json.loads((ROOT / "docs/production" / slug / "walk.json").read_text())
    width = stops[-1] + 640
    landmarks = [dict(name=name, x=cam + 320, y=item["floor"])
                 for cam, name in zip(stops, item["stops"])]
    room = dict(version=1, id=slug, name=item["title"], width=width, floor=item["floor"],
                cameraStops=stops, spawn=[plan["start"], item["floor"]], shelves=item["ledges"],
                exits=[], landmarks=landmarks, patrols=[], safe=[[16, width - 16]])
    game = {key: layout[key] for key in ("title", "width", "height", "layers")}
    out.mkdir(parents=True, exist_ok=True)
    for name, data in (("game", game), (slug, room)):
        with (out / f"{name}.json").open("x") as file:
            json.dump(data, file, indent=2)
            file.write("\n")
    return timings


def main(*, legacy=False):
    parser = argparse.ArgumentParser(description=__doc__)
    if legacy:
        parser.add_argument("out", type=Path)
    else:
        parser.add_argument("--out", type=Path, required=True)
        parser.add_argument("slugs", nargs="*")
    args = parser.parse_args()
    out = args.out.resolve()
    checkout = ROOT.parents[1] if ROOT.parent.name == ".worktrees" else ROOT
    if out.is_relative_to(checkout) or (out.exists() and (not out.is_dir() or any(out.iterdir()))):
        parser.error("Choose an empty directory outside the checkout")

    items = {h["slug"]: h for h in hunts.studies(ROOT) if "scene" in h}
    slugs = ["old-waterline"] if legacy else args.slugs or items
    if not slugs or set(slugs) - items.keys() or len(set(slugs)) != len(slugs):
        parser.error(f"Choose distinct commissioned scenes from {', '.join(items)}")
    timings = {}
    for slug in slugs:
        timings.update(export(out if legacy else out / slug, items[slug]))

    # Send the original Lua frame durations to the test without adding game data.
    test, key = ("TestOldWaterline", "OLD_WATERLINE_DIR") if legacy else ("TestHuntExports", "HUNTS_DIR")
    env = dict(os.environ, HUNT_FRAME_MS=json.dumps(timings))
    env[key] = str(out)
    subprocess.run(["go", "test", "./internal/expedition", "-count=1", "-run", f"^{test}$", "-v"],
                   cwd=ROOT, env=env, check=True)


if __name__ == "__main__":
    main()
