"""Pack a data-only scene into an offline preview, optionally export its home frame."""
import argparse
import base64
import hashlib
import json
import re
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
TEMPLATE = Path(__file__).with_name("scene.html")
SOURCES = ("docs/art/scenes/", "docs/art/studies/", "assets/sprites/", "assets/gear/",
           "assets/golden/")


def check(condition, message):
    if not condition:
        raise ValueError(message)


def number(value, low, high, field):
    check(type(value) is int and low <= value <= high, f"{field} must be {low}..{high}")


def local(root, path):
    check(path.resolve() == path and path.is_relative_to(root) and path.is_file(),
          f"Expected a local regular file at {path}")
    return path


def png(root, name):
    path = local(root, root / name)
    with Image.open(path, formats=["PNG"]) as image:
        check(image.width * image.height <= 16777216, f"Oversize image {name}")
        image.verify()
    return path.read_bytes()


def data_url(blob):
    return "data:image/png;base64," + base64.b64encode(blob).decode("ascii")


def pack(root, path):
    scene = json.loads(local(root, path).read_text(encoding="utf-8"))
    check(isinstance(scene, dict) and set(scene) <= {
        "version", "title", "target", "width", "height", "layers"}, "Unknown scene fields")
    number(scene.get("version"), 1, 1, "version")
    check(isinstance(scene.get("title"), str) and scene["title"].strip(), "Missing title")
    for field in ("width", "height"):
        number(scene.get(field), 1, 4096, field)
    layers = scene.get("layers")
    check(isinstance(layers, list) and 1 <= len(layers) <= 128, "Expected 1..128 layers")
    images, ids = {}, set()
    for layer in layers:
        check(isinstance(layer, dict) and set(layer) <= {
            "id", "image", "x", "y", "opacity", "scale", "parallax", "shadows"},
            "Unknown layer fields")
        key = layer.get("id")
        check(isinstance(key, str) and key.strip() and key not in ids, f"Bad or repeated id {key}")
        ids.add(key)
        name = layer.get("image")
        check(isinstance(name, str) and name.startswith(SOURCES) and name.endswith(".png")
              and ".." not in Path(name).parts, f"Invalid layer path in {key}")
        if name not in images:
            images[name] = data_url(png(root, name))
        for axis in ("x", "y"):
            number(layer.get(axis), -65536, 65536, key + " " + axis)
        for field, low, high in (("scale", 1, 400), ("opacity", 0, 100), ("parallax", 0, 400)):
            number(layer.get(field, 100), low, high, key + " " + field)
        shadows = layer.get("shadows", [])
        check(isinstance(shadows, list), f"Invalid shadows in {key}")
        for row in shadows:
            check(isinstance(row, list) and len(row) == 5 and isinstance(row[4], str)
                  and re.fullmatch("#[0-9a-fA-F]{8}", row[4]), f"Invalid shadow in {key}")
            for i, n in enumerate(row[:4]):
                number(n, -65536 if i < 2 else 1, 65536, key + " shadow")
    reference = None
    if "target" in scene:
        target = scene["target"]
        check(isinstance(target, str) and re.fullmatch("[a-z0-9-]+", target), "Invalid target")
        folder = root / "docs/art/targets"
        registry = json.loads(local(root, folder / "approved.json").read_text())
        blob = png(root, f"docs/art/targets/{target}.png")
        check(hashlib.sha256(blob).hexdigest() == registry.get(target), "Unapproved target")
        reference = data_url(blob)
    return dict(scene=scene, images=images, reference=reference)


def page(bundle):
    payload = json.dumps(bundle, sort_keys=True).replace("<", "\\u003c")
    return TEMPLATE.read_text(encoding="utf-8").replace("/*SCENE*/", payload)


def render(html, output):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        tab = browser.new_page(offline=True)
        tab.set_content(html)
        tab.wait_for_selector("#png[href]", state="attached")
        output.write_bytes(base64.b64decode(tab.locator("#png").get_attribute("href").split(",")[1]))
        browser.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scene", type=Path)
    parser.add_argument("--html", type=Path)
    parser.add_argument("--png", type=Path)
    args = parser.parse_args()
    try:
        html = page(pack(ROOT, args.scene.absolute()))
        if args.html:
            args.html.write_text(html, encoding="utf-8")
        if args.png:
            render(html, args.png)
        if not (args.html or args.png):
            print(html)
    except (ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
