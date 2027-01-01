"""Pack a data-only scene into an offline preview, optionally export its home frame."""
import argparse
import base64
import hashlib
import json
import re
from pathlib import Path

from PIL import Image

from artkit.context import ArtContext
from artkit.lua import ArtError
from artkit.timeline import timeline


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


def clip(ctx, name, animation, cache):
    check(isinstance(animation, dict) and set(animation) <= {"tag", "offsetMs", "speed", "travelMs"},
          f"Invalid animation for {name}")
    number(animation.get("offsetMs", 0), 0, 3600000, "offsetMs")
    number(animation.get("travelMs", 0), 0, 3600000, "travelMs")
    number(animation.get("speed", 100), 1, 400, "speed")
    if name not in cache:
        path = ctx.root / name
        source = path.with_suffix(".lua")
        if path.name == "render.png" and name.startswith("assets/"):
            source = path.with_name("sprite.lua")
        with Image.open(path, formats=["PNG"]) as image:
            cache[name] = timeline(ctx, source, path, *image.size)
    width, durations, tags = cache[name]
    start, end = 0, len(durations)
    if "tag" in animation:
        matches = [t for t in tags if t["name"] == animation["tag"]]
        check(len(matches) == 1, f"Missing or ambiguous tag in {name}")
        start, end = matches[0]["from"] - 1, matches[0]["to"]
    return dict(width=width, start=start, ms=durations[start:end])


def check_motion(motion, key):
    check(isinstance(motion, dict) and set(motion) <= {"periodMs", "offsetMs", "keys"},
          f"Invalid motion on {key}")
    period = motion.get("periodMs")
    number(period, 1, 3600000, key + " motion period")
    number(motion.get("offsetMs", 0), 0, 3600000, key + " motion offset")
    keys = motion.get("keys")
    check(isinstance(keys, list) and 2 <= len(keys) <= 64, f"Expected 2..64 motion keys on {key}")
    previous = -1
    for row in keys:
        check(isinstance(row, list) and len(row) == 4, f"Invalid motion key on {key}")
        ms, x, y, alpha = row
        number(ms, previous + 1, 0 if previous < 0 else period - 1, key + " key time")
        number(x, -4096, 4096, key + " motion x")
        number(y, -4096, 4096, key + " motion y")
        number(alpha, 0, 100, key + " motion opacity")
        previous = ms


def pack(root, path, *, timelines=None):
    scene = json.loads(local(root, path).read_text(encoding="utf-8"))
    check(isinstance(scene, dict) and set(scene) <= {
        "version", "title", "target", "width", "height", "layers", "cameraStops"}, "Unknown scene fields")
    number(scene.get("version"), 1, 1, "version")
    check(isinstance(scene.get("title"), str) and scene["title"].strip(), "Missing title")
    for field in ("width", "height"):
        number(scene.get(field), 1, 4096, field)
    stops = scene.get("cameraStops", [0])
    check(isinstance(stops, list) and 1 <= len(stops) <= 8 and stops[0] == 0,
          "Expected 1..8 cameraStops starting at 0")
    for x in stops:
        number(x, 0, 65536, "camera stop")
    check(stops == sorted(set(stops)), "cameraStops must increase")
    layers = scene.get("layers")
    check(isinstance(layers, list) and 1 <= len(layers) <= 160, "Expected 1..160 layers")
    images, ids = {}, set()
    ctx = ArtContext.from_env(root)
    # A single export can validate dozens of scenes sharing the same Lua strips.
    clips = {}
    cache = {} if timelines is None else timelines
    for layer in layers:
        check(isinstance(layer, dict) and set(layer) <= {
            "id", "image", "x", "y", "opacity", "scale", "parallax", "shadows", "animation", "motion"},
            "Unknown layer fields")
        key = layer.get("id")
        check(isinstance(key, str) and key.strip() and key not in ids, f"Bad or repeated id {key}")
        ids.add(key)
        name = layer.get("image")
        check(isinstance(name, str) and name.startswith(SOURCES) and name.endswith(".png")
              and ".." not in Path(name).parts, f"Invalid layer path in {key}")
        if name not in images:
            images[name] = data_url(png(root, name))
        if "motion" in layer:
            check_motion(layer["motion"], key)
        if "animation" in layer:
            clips[key] = clip(ctx, name, layer["animation"], cache)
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
    return dict(scene=scene, images=images, reference=reference, clips=clips)


def with_motion(template):
    return template.replace("/*LAYER_MOTION*/", TEMPLATE.with_name("layer_motion.js").read_text())


def page(bundle):
    payload = json.dumps(bundle, sort_keys=True).replace("<", "\\u003c")
    return with_motion(TEMPLATE.read_text(encoding="utf-8")).replace("/*SCENE*/", payload)


def render(html, output, time_ms=0):
    from playwright.sync_api import sync_playwright
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        tab = browser.new_page(offline=True)
        tab.set_content(html)
        tab.wait_for_selector("#png[href]", state="attached")
        if time_ms:
            tab.evaluate("ms => seek(ms)", time_ms)
        output.write_bytes(base64.b64decode(tab.locator("#png").get_attribute("href").split(",")[1]))
        browser.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scene", type=Path)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--html", type=Path)
    parser.add_argument("--png", type=Path)
    parser.add_argument("--time-ms", type=int, default=0, help="PNG sample time in milliseconds")
    args = parser.parse_args()
    if args.time_ms < 0 or (args.time_ms and not args.png):
        parser.error("--time-ms needs --png and a nonnegative sample time")
    try:
        html = page(pack(args.root.resolve(), args.scene.absolute()))
        if args.html:
            args.html.write_text(html, encoding="utf-8")
        if args.png:
            render(html, args.png, args.time_ms)
        if not (args.html or args.png):
            print(html)
    except (ValueError, OSError, ArtError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
