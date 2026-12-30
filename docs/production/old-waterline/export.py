"""Export and test the isolated Old Waterline room from a worktree root.

    PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" \
      ../../.venv/bin/python docs/production/old-waterline/export.py "$(mktemp -d)"

The two JSON files use existing art paths. Nothing is registered or embedded.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/art"))
import hunts
import scene

SLUG = "old-waterline"


def native_animation(layer, clip):
    """Match the compositor's time * speed / 100 + offset on FernCycle."""
    key = layer["id"]
    anim = layer["animation"]
    with Image.open(ROOT / layer["image"]) as strip:
        if (clip["start"] != 0 or strip.width != 12 * clip["width"]
                or clip["ms"] not in ([200] * 12, [250] * 12)
                or anim.get("travelMs")):
            raise ValueError(f"{key} must use one full uniform 12-frame strip")
    pace = clip["ms"][0]
    speed, rem_speed = divmod(anim.get("speed", 100) * 200, pace)
    offset, rem_offset = divmod(anim.get("offsetMs", 0) * 200, pace)
    if rem_speed or rem_offset:
        raise ValueError(f"{key} timing cannot be represented exactly on FernCycle")
    return dict(tag="FernCycle", speed=speed, offsetMs=offset)


def export(out):
    item, = (h for h in hunts.studies(ROOT) if h["slug"] == SLUG)
    bundle = scene.pack(ROOT, ROOT / "docs/art/scenes" / SLUG / "scene.json")
    layout = bundle["scene"]
    stops = [640*i for i in range(len(item["stops"]))]
    if (item["scene"] != SLUG or layout["title"] != item["title"]
            or (layout["width"], layout["height"], layout["cameraStops"]) != (640, 360, stops)
            or len(stops) != 5):
        raise ValueError("Expected the five-screen Old Waterline study")

    stages = []
    for layer in layout["layers"]:
        if not layer["image"].startswith("docs/art/studies/") or layer.get("shadows"):
            raise ValueError(f"Unsupported study layer {layer['id']}")
        if "animation" in layer:
            layer["animation"] = native_animation(layer, bundle["clips"][layer["id"]])
        if layer["image"] == "docs/art/studies/old-waterline-stage/stage.png":
            with Image.open(ROOT / layer["image"]) as image:
                if image.width != 144 or any(layer.get(k, 100) != 100 for k in ("scale", "parallax")):
                    raise ValueError("Expected a 144 px stage at player depth")
                stages.append([layer["x"], layer["x"] + image.width, layer["y"]])
    if stages != item["ledges"] or len(stages) != 3:
        raise ValueError("Stage placement must match the three walkable shelves")

    plan = json.loads(Path(__file__).with_name("walk.json").read_text())
    width = stops[-1] + 640
    landmarks = [dict(name=name, x=cam + 320, y=item["floor"])
                 for cam, name in zip(stops, item["stops"])]
    room = dict(version=1, id=SLUG, name=item["title"], width=width, floor=item["floor"],
                cameraStops=stops, spawn=[plan["start"], item["floor"]], shelves=stages,
                exits=[], landmarks=landmarks, patrols=[], safe=[[16, width - 16]])
    game = {key: layout[key] for key in ("title", "width", "height", "layers")}
    out.mkdir(parents=True, exist_ok=True)
    for name, data in (("game", game), (SLUG, room)):
        with (out / f"{name}.json").open("x") as file:
            json.dump(data, file, indent=2)
            file.write("\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="empty directory outside the checkout")
    out = parser.parse_args().out.resolve()
    checkout = ROOT.parents[1] if ROOT.parent.name == ".worktrees" else ROOT
    if out.is_relative_to(checkout) or (out.exists() and (not out.is_dir() or any(out.iterdir()))):
        parser.error("Choose an empty directory outside the checkout")
    export(out)
    subprocess.run(["go", "test", "./internal/expedition", "-count=1", "-run", "^TestOldWaterline$", "-v"],
                   cwd=ROOT, env=dict(os.environ, OLD_WATERLINE_DIR=str(out)), check=True)
