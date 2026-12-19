"""Supply approved UI references to coder jobs without running branch HTML."""
import base64
import hashlib
import io
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ASSEMBLIES = ("inventory-02", "skills-03", "journal-03", "hud-06", "map-01",
              "professions-03", "social-02")
PREVIEW_STUDIES = ("settings-01", "character-03")
STUDIES = PREVIEW_STUDIES + ASSEMBLIES
PREVIEWS = "docs/ui/previews/"
ORIGIN = "https://study.invalid/"
ASSETS = (
    "docs/art/targets/caelbridge-panorama-v1.png",
    "docs/art/targets/glasswater-landing-v2.png",
    "docs/art/targets/reedbank-trail-panorama-v1.png",
    "docs/art/studies/first-crossing-motion/traveller.png",
    "docs/art/studies/first-crossing-motion/palm-wave.png",
    "docs/art/studies/first-crossing-motion/heavy-aether.png",
    *(PREVIEWS + "images/" + name + ".png" for name in ("atlas", "character", "hud-tracked", "reedbank")),
)


def requested(issue: Path) -> bool:
    return bool(re.search(r"#(?:114|224|21[6-9]|22[0-2])\b|docs/production/art-studio-seven\b|docs/ui/|^# Issue #\d+: UI\b", issue.read_text(), re.I | re.M))


def assembly_images(main: Path):
    """Use only the seven pinned exports in the trusted checkout."""
    folder = main / "factory/references"

    def read(path):
        if path.resolve(strict=True) != path:
            raise ValueError(f"linked reference: {path.name}")
        return path.read_bytes()

    manifest = read(folder / "assembly.sha256").decode().splitlines()
    sources = [main / "docs/production/art-studio-seven/inputs.sha256",
               *(folder / f"{name}.png" for name in ASSEMBLIES)]
    for path, line in zip(sources, manifest, strict=True):
        data = read(path)
        if line != f"{hashlib.sha256(data).hexdigest()}  {path.name}":
            raise ValueError(f"unexpected assembly reference: {path.name}")
        if path.suffix == ".png":
            yield path.stem, data


def render(main: Path, dest: Path):
    from PIL import Image
    from playwright.sync_api import sync_playwright

    # Only serve these files from the trusted checkout. No card-supplied paths,
    # worker source, file URLs or web requests are involved.
    pages = [PREVIEWS + name + ".html" for name in PREVIEW_STUDIES]
    files = {ORIGIN + name: main / name for name in (*pages, *ASSETS)}
    for path in files.values():
        if path.resolve(strict=True) != path:
            raise ValueError(f"linked reference: {path.name}")

    def serve(route):
        path = files.get(route.request.url)
        if path:
            route.fulfill(path=path)
        else:
            route.abort()

    lines = ["# Approved UI comparison images", "",
             "Native 640x360 canvases. 2x and 3x are nearest-neighbour enlargements.",
             "Use #224 Art Studio assemblies for appearance. Older interaction previews are for behaviour only.",
             "Read only the relevant PNGs. These are references, never evidence of game behaviour.", ""]
    for name, data in assembly_images(main):
        with Image.open(io.BytesIO(data)) as image:
            if image.size != (640, 360):
                raise ValueError(f"wrong native size: {name}")
            for scale in (1, 2, 3):
                path = dest / f"{name}-{scale}x.png"
                if scale == 1:
                    path.write_bytes(data)
                else:
                    image.resize((640 * scale, 360 * scale), Image.Resampling.NEAREST).save(path)
                lines.append(f"- #224 assembly factory/references/{name}.png at {scale}x: {path}")
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        context = browser.new_context(service_workers="block", reduced_motion="reduce", offline=True)
        context.route("**/*", serve)
        for name, source in zip(PREVIEW_STUDIES, pages):
            page = context.new_page()
            page.set_default_timeout(10000)
            page.goto(ORIGIN + source)
            page.wait_for_function("() => typeof ready !== 'undefined' && ready")
            page.locator("#native").click()
            canvas = page.locator("canvas").first
            if name == "settings-01" and not page.evaluate("limit() > 0"):
                raise ValueError("Settings scrollbar state changed")
            for scale in (1, 2, 3):
                encoded = canvas.evaluate("""(src, scale) => {
                    if (src.width !== 640 || src.height !== 360) throw Error('wrong native size');
                    const dst = document.createElement('canvas');
                    dst.width = src.width * scale;
                    dst.height = src.height * scale;
                    const ctx = dst.getContext('2d');
                    ctx.imageSmoothingEnabled = false;
                    ctx.drawImage(src, 0, 0, dst.width, dst.height);
                    return dst.toDataURL().split(',')[1];
                }""", scale)
                path = dest / f"{name}-{scale}x.png"
                path.write_bytes(base64.b64decode(encoded, validate=True))
                lines.append(f"- {source} at {scale}x: {path}")
            page.close()
        browser.close()
    (dest / "references.md").write_text("\n".join(lines) + "\n")


def prepare(main: Path, folder: Path) -> Path:
    """Render into a fresh private directory, including after an interrupted run."""
    dest = Path(tempfile.mkdtemp(prefix="ui-refs-", dir=folder))
    subprocess.run([str(main / ".venv/bin/python"), "-I", str(Path(__file__).resolve()),
                    str(main), str(dest)], cwd=main, check=True, timeout=120)
    return dest / "references.md"


if __name__ == "__main__":
    render(Path(sys.argv[1]), Path(sys.argv[2]))
