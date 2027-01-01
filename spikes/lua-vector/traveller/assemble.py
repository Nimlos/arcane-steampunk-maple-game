"""Compose the Traveller SVG and build the private, offline art review."""
import argparse
import base64
import json
from pathlib import Path
from xml.etree import ElementTree as ET

HERE = Path(__file__).resolve().parent
STUDIES = HERE.parents[2] / "docs/art/studies"
SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)
PARTS = {
    "head": ("neck", "head"),
    "mantle": ("mantle",),
    "torso": ("torso", "cowl"),
    "arms": ("near-arm", "far-arm"),
    "legs": ("legs",),
    "kit": ("kit",),
}
ORDER = ("mantle", "far-arm", "legs", "neck", "torso", "kit", "near-arm", "head", "cowl")


def compose():
    ids = set()
    layers = {}
    parts = {}
    for part, groups in PARTS.items():
        src = (HERE / "parts" / (part + ".svg")).read_text()
        root = ET.fromstring(src)
        if root.get("viewBox") != "0 0 640 640" or {g.get("id") for g in root} != set(groups):
            raise ValueError(f"{part} needs a 640 square and groups {groups}")
        for node in root.iter():
            if node.tag.rsplit("}", 1)[-1] not in {
                "svg", "g", "path", "circle", "ellipse", "rect", "polygon",
                "polyline", "line", "defs", "clipPath",
            }:
                raise ValueError(f"Unexpected element in {part}: {node.tag}")
            key = node.get("id")
            if key:
                if key in ids:
                    raise ValueError(f"Repeated SVG id {key}")
                ids.add(key)
        for g in root:
            layers[g.get("id")] = g
        parts[part] = src
    if set(layers) != set(ORDER):
        raise ValueError("Check draw order")
    figure = ET.Element(f"{{{SVG}}}svg", width="640", height="640", viewBox="0 0 640 640")
    figure.extend(layers[key] for key in ORDER)
    return ET.tostring(figure, encoding="unicode"), parts


def write(out, backgrounds):
    figure, parts = compose()
    out.mkdir(exist_ok=True, parents=True)
    (out / "traveller.svg").write_text(figure)
    if backgrounds:
        scenes = json.loads(backgrounds.read_text())
        data = {"all": figure, **parts}
        for name in ("orchard", "sluice"):
            data[name] = scenes[name]["pixel"]
        strip = (STUDIES / "traveller-refinish/traveller.png").read_bytes()
        data["pixel"] = "data:image/png;base64," + base64.b64encode(strip).decode()
        page = (HERE / "sheet.html").read_text()
        (out / "index.html").write_text(page.replace("/*DATA*/", json.dumps(data).replace("<", "\\u003c")))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    parser.add_argument("--backgrounds", type=Path, help="data.json from the earlier landscape study")
    args = parser.parse_args()
    write(args.out, args.backgrounds)
