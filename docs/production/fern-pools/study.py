"""Pack the H3 traversal study for the private desk. No game files are generated."""
import argparse
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools/art"))

import scene
from artkit.context import ArtContext


def build():
    ctx = ArtContext.from_env(ROOT)
    data = json.loads((HERE / "route.json").read_text())
    data["body"] = json.loads((ROOT / "data/tuning.json").read_text())["player"]
    source = scene.pack(ROOT, ROOT / "docs/art/scenes/fern-pools/scene.json")
    data["images"] = {Path(key).stem: url for key, url in source["images"].items()}
    data["clips"] = {}
    clearing = []
    for layer in source["scene"]["layers"]:
        key = Path(layer["image"]).stem
        if layer["id"] in source["clips"]:
            data["clips"][key] = source["clips"][layer["id"]]
        clearing.append(dict(key=key, x=layer["x"], y=layer["y"],
                             scale=layer.get("scale", 100), opacity=layer.get("opacity", 100),
                             offset=layer.get("animation", {}).get("offsetMs", 0)))
    data["clearing"] = clearing
    for name in ("ledge", "cascade", "bridge", "trunk", "brace", "pendant"):
        path = f"docs/art/studies/fern-route/{name}.png"
        data["images"][name] = scene.data_url(scene.png(ROOT, path))
        if name in ("cascade", "pendant"):
            data["clips"][name] = scene.clip(ctx, path, {}, {})
    actor = "docs/art/studies/first-crossing-motion/traveller.png"
    data["images"]["traveller"] = scene.data_url(scene.png(ROOT, actor))
    cache = {}
    data["poses"] = {tag: scene.clip(ctx, actor, {"tag": tag}, cache)
                     for tag in ("Idle", "Run", "Jump", "Fall", "Land")}
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    payload = json.dumps(build(), separators=(",", ":"), sort_keys=True).replace("<", "\\u003c")
    html = (HERE / "study.html").read_text().replace("/*DATA*/", payload)
    args.out.write_text(html)


if __name__ == "__main__":
    main()
