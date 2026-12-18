"""Play the offline gallery in headless Chromium and check what it shows at 1x.

    gallery_check.py --out <folder> [<image path> ...]

Run it from the repo root, like gallery.py; without image paths it checks every study.
For each image it opens the real gallery page, selects the entry, sets 1x pixels and plays
every clip (all frames, then each tag) on a fake clock. It passes when, for every frame,
the canvas is the image's own size at 1x, shows exactly that frame of the submitted
strip, stays up for the frame's Lua duration and then moves on to the next frame of the
clip, wrapping at the end.

It writes <folder>/gallery.html, one 1x screenshot of each clip's first frame, and
<folder>/gallery.md: "GALLERY: PASS" or "GALLERY: FAIL", then one PASS or FAIL line per
clip. It exits 0 on PASS and 1 on FAIL. Chromium writes only to TMPDIR, so a sandbox
that makes /tmp read-only must point TMPDIR at a writable folder.

It runs Lua and decodes PNGs from the checkout: the factory runs it only in its sandbox.
"""
import argparse
import base64
import hashlib
import json
import re
import sys
from io import BytesIO
from pathlib import Path

from PIL import Image, ImageChops

from artkit.context import ArtContext
from artkit.lua import ArtError
from gallery import items, page
import scene
from scene_motion import schedule
import scene_packets

VIEWPORT = {"width": 1600, "height": 1000}  # fits a 640x360 frame at 1x beside the list
PIXELS = """() => {
  const d = ctx.getImageData(0, 0, current.w, current.h).data;
  let s = '';
  for (let i = 0; i < d.length; i += 0x8000) s += String.fromCharCode.apply(null, d.subarray(i, i + 0x8000));
  return btoa(s);
}"""
STATE = "() => ({frame, playing, text: el('frame').textContent})"


def _normal(image: Image.Image) -> Image.Image:
    """RGBA with the colour of fully transparent pixels zeroed, as a canvas reads them."""
    image = image.convert("RGBA")
    alpha = image.getchannel("A")
    clear = alpha.point(lambda a: 255 if a == 0 else 0)
    image.paste((0, 0, 0, 0), mask=clear)
    return image


def _same(shown: Image.Image, want: Image.Image) -> bool:
    """True when shown is want, allowing the canvas's premultiplied rounding on partial alpha."""
    shown, want = _normal(shown), _normal(want)
    if shown.getchannel("A").tobytes() != want.getchannel("A").tobytes():
        return False
    diff = ImageChops.difference(shown.convert("RGB"), want.convert("RGB"))
    if not diff.getbbox():
        return True
    rgb, alpha = diff.tobytes(), want.getchannel("A").tobytes()
    return all(not a or max(rgb[3 * i:3 * i + 3]) <= 255 // a + 1 for i, a in enumerate(alpha))


def _one_line(text: str) -> str:
    """text as one printable line: a Lua tag name could otherwise forge report lines."""
    return "".join(c if c.isprintable() else " " for c in " ".join(str(text).split()))


def _slug(text: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]+", "-", text).strip("-") or "clip"


def check_item(pg, item: dict, out: Path) -> list[str]:
    """Play every clip of item in the open gallery page; one PASS or FAIL line per clip."""
    path, w, h, ms = item["path"], item["w"], item["h"], item["ms"] or [0]
    strip = Image.open(BytesIO(base64.b64decode(item["image"])), formats=["PNG"])
    strip.load()
    pg.evaluate_handle("p => items.find(i => i.path === p).button", path).as_element().click()
    pg.select_option("#zoom", "1")
    size = pg.evaluate("() => [canvas.width, canvas.height, canvas.getBoundingClientRect().width,"
                       " canvas.getBoundingClientRect().height]")
    if size != [w, h, w, h]:
        return [f"FAIL {path}: the canvas is {size[0]}x{size[1]} shown at "
                f"{size[2]:g}x{size[3]:g}, not {w}x{h} at 1x"]
    clips = [("all frames", "-1", 0, len(ms) - 1)]
    clips += [(_one_line(t["name"]), str(i), t["from"] - 1, t["to"] - 1)
              for i, t in enumerate(item["tags"])]
    lines = []
    # The clip menu exists only for tagged animations; select() already chose all frames.
    choose = len(ms) > 1 and bool(item["tags"])
    for name, value, start, end in clips:
        if choose:
            pg.select_option("#clip", value)
        why = _play(pg, strip, w, h, ms, start, end)
        frames = end - start + 1
        if why:
            lines.append(f"FAIL {path} {name}: {why}")
            continue
        shot = out / f"{_slug(Path(path).parent.name)}-{_slug(Path(path).stem)}-{_slug(name)}.png"
        if choose:
            pg.select_option("#clip", value)  # back to the clip's first frame
        elif len(ms) > 1:
            pg.evaluate("() => range()")  # the menu is hidden: rewind as "All frames" does
        pg.locator("#screen").screenshot(path=str(shot))
        timing = ", ".join(str(m) for m in ms[start:end + 1])
        lines.append(f"PASS {path} {name}: {frames} frame{'s' * (frames != 1)} at 1x "
                     f"{w}x{h}, {timing} ms, screenshot {shot.name}")
    return lines


def _play(pg, strip: Image.Image, w: int, h: int, ms: list[int], start: int, end: int) -> str:
    """Why playing frames start..end (0-based) once round, and back to start, went wrong."""
    order = list(range(start, end + 1)) + [start]
    for k, want in enumerate(order):
        state = pg.evaluate(STATE)
        if state["frame"] != want:
            return f"showed frame {state['frame'] + 1} where frame {want + 1} belongs"
        if len(ms) > 1 and not state["playing"]:
            return f"stopped playing at frame {want + 1}"
        shown = Image.frombytes("RGBA", (w, h), base64.b64decode(pg.evaluate(PIXELS)))
        if not _same(shown, strip.crop((want * w, 0, (want + 1) * w, h))):
            return f"frame {want + 1} doesn't match its pixels in the submitted image"
        if k == len(order) - 1 or len(ms) == 1:
            break
        pg.clock.run_for(ms[want] - 1)
        if pg.evaluate(STATE)["frame"] != want:
            return f"frame {want + 1} left before its {ms[want]} ms"
        pg.clock.run_for(1)
    return ""


def check_scene(browser, root: Path, out: Path, path: str, *, attest=False) -> list[str]:
    """Capture the committed layout with the same renderer as the offline preview."""
    bundle = scene.pack(root, root / path)
    layout = bundle["scene"]
    tab = browser.new_page(offline=True)
    try:
        tab.set_content(scene.page(bundle))
        tab.wait_for_selector("#png[href]", state="attached")
        lines = []
        slug = Path(path).parent.name
        index = out / f"scene-{slug}-motion.md"
        rows = [hashlib.sha256((root / path).read_bytes()).hexdigest()]
        size = 0
        for direction, x, ms in schedule(bundle):
            data = tab.evaluate("""([x, t]) => {
                el('camera').value = x;
                if (+el('camera').value !== x) throw Error('Camera clamped');
                seek(t);
                return el('png').href.split(',')[1];
            }""", [x, ms])
            prefix = "" if direction == "stop" else direction + "-"
            shot = out / f"scene-{slug}-{prefix}x{x}-t{ms}.png"
            pixels = base64.b64decode(data, validate=True)
            size += len(pixels)
            if len(pixels) > 16 * 1024**2 or size > 256 * 1024**2:
                raise ValueError(f"Oversize scene capture {shot.name}")
            shot.write_bytes(pixels)
            rows.append(f"{hashlib.sha256(pixels).hexdigest()} {shot.name}")
            if direction == "stop" and ms in (0, 500):
                lines.append(f"PASS {path} at 1x {layout['width']}x{layout['height']} "
                             f"camera {x}, {ms} ms, screenshot {shot.name}")
        index.write_text("\n".join(rows) + "\n")
        sheets = scene_packets.build(out, slug, bundle, index)
        if attest:
            from scene_proof import evidence
            data = evidence(root, out, slug, bundle, rows[0], browser.version)
            blob = json.dumps(data, sort_keys=True, separators=(",", ":")).encode()
            (out / f"scene-{slug}-evidence.md").write_bytes(blob)
            lines.append(f"PASS {path} evidence sha256 {hashlib.sha256(blob).hexdigest()}")
        lines.append(f"PASS {path} sheets sha256 {sheets}")
        lines.append(f"PASS {path} {len(rows)-1} frames, {index.name} "
                     f"sha256 {hashlib.sha256(index.read_bytes()).hexdigest()}")
        return lines
    finally:
        tab.close()


def run(ctx: ArtContext, out: Path, paths: list[str], *, attest=False) -> list[str]:
    """Check paths (default: every study) and return the result lines."""
    from playwright.sync_api import sync_playwright

    layouts = [p for p in paths if p.endswith("/scene.json")]
    stills = [p for p in paths if p not in layouts]
    entries = items(ctx) if stills or not paths else []
    by_path = {e["path"]: e for e in entries}
    wanted = stills or [e["path"] for e in entries if e["group"] == "Studies"]
    lines = [f"FAIL {p}: not in the gallery" for p in wanted if p not in by_path]
    targets = [by_path[p] for p in wanted if p in by_path]
    html = out / "gallery.html"
    html.write_text(page(entries))
    if not targets and not layouts:
        return lines or ["FAIL gallery: no images to check"]
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        try:
            for path in layouts:
                lines += check_scene(browser, ctx.root, out, path, attest=attest)
            if not targets:
                return lines
            pg = browser.new_page(viewport=VIEWPORT, reduced_motion="no-preference")
            pg.clock.install(time=0)
            pg.clock.pause_at(1000)  # only run_for moves time: no frame changes on its own
            pg.goto(html.resolve().as_uri())
            pg.wait_for_function("() => items.every(i => !i.button.disabled)")
            for item in targets:
                lines += check_item(pg, item, out)
        finally:
            browser.close()
    return lines


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("--attest-scene", action="store_true")
    parser.add_argument("--out", required=True, help="folder for gallery.md and screenshots")
    parser.add_argument("paths", nargs="*", help="images to check, relative to the repo root")
    args = parser.parse_args(argv)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    try:
        lines = run(ArtContext.from_env(Path.cwd()), out, args.paths, attest=args.attest_scene)
    except ImportError as error:
        lines = [f"FAIL gallery: Playwright is missing ({error}): run "
                 "`.venv/bin/pip install -r tools/art/requirements.txt`"]
    except (ArtError, OSError, ValueError) as error:
        lines = [f"FAIL gallery: {error}"]
    except Exception as error:  # Playwright's own errors, such as a missing browser
        first = str(error).strip().splitlines()[0] if str(error).strip() else type(error).__name__
        lines = [f"FAIL gallery: {type(error).__name__}: {first}"]
        if "Executable doesn't exist" in str(error):
            lines.append("  install it with `.venv/bin/python -m playwright install chromium`")
    verdict = "FAIL" if any(line.startswith("FAIL") for line in lines) else "PASS"
    lines = [_one_line(line) if not line.startswith("  ") else "  " + _one_line(line)
             for line in lines]
    (out / "gallery.md").write_text("\n".join([f"GALLERY: {verdict}", *lines]) + "\n")
    print(f"GALLERY: {verdict}")
    return 0 if verdict == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
