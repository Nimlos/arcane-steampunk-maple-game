"""Maintainer-only export from a trusted checkout with the pinned review history."""
import base64
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile

from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
STUDIO = ROOT / "docs/production/art-studio-seven"
ORIGIN = "https://studio.invalid/"
SCREENS = ("inventory-02", "skills-03", "journal-03", "hud-06", "map-01",
           "professions-03", "social-02")


def export():
    manifest = STUDIO / "inputs.sha256"
    for line in manifest.read_text().splitlines():
        digest, name = line.split("  ", 1)
        path = ROOT / name
        if path.resolve(strict=True) != path or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f"Unexpected studio input {name}")
    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        gallery = Path(tmp) / "gallery.html"
        subprocess.run([sys.executable, "-I", str(STUDIO / "build.py"), str(gallery)], check=True)
        browser = pw.chromium.launch()
        context = browser.new_context(offline=True, service_workers="block", reduced_motion="reduce")
        context.route("**/*", lambda route: route.fulfill(path=gallery)
                      if route.request.url == ORIGIN else route.abort())
        page = context.new_page()
        page.goto(ORIGIN)
        images = {}
        for index, name in enumerate(SCREENS):
            page.locator("#tabs button").nth(index).click()
            page.wait_for_function("""n => {
                try { return document.querySelector('iframe').contentWindow.eval(
                    'ready && screenIndex === ' + n) } catch { return false }
            }""", arg=index)
            frame = page.frames[1]
            frame.evaluate("document.fonts.ready.then(() => draw())")
            if name == "skills-03" and frame.evaluate("limit() > 0"):
                raise ValueError("Skills scrollbar state changed")
            data = frame.evaluate("""() => {
                if (c.canvas.width !== 640 || c.canvas.height !== 360) throw Error('wrong size');
                return c.canvas.toDataURL().split(',')[1];
            }""")
            images[name] = base64.b64decode(data, validate=True)
        browser.close()
    for name, image in images.items():
        (HERE / f"{name}.png").write_bytes(image)
    (HERE / "assembly.sha256").write_text(
        f"{hashlib.sha256(manifest.read_bytes()).hexdigest()}  inputs.sha256\n" +
        "".join(f"{hashlib.sha256(image).hexdigest()}  {name}.png\n" for name, image in images.items()))


if __name__ == "__main__":
    export()
