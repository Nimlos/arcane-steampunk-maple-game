"""Supply the approved #114 studies to coder jobs without running branch HTML."""
import base64
from pathlib import Path
import re
import subprocess
import sys
import tempfile

STUDIES = ("skills-03", "settings-01", "inventory-02", "character-03", "hud-06",
           "journal-03", "map-01", "professions-03", "social-02")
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
    return bool(re.search(r"#114\b|docs/ui/|^# Issue #\d+: UI\b", issue.read_text(), re.I | re.M))


def render(main: Path, dest: Path):
    from playwright.sync_api import sync_playwright

    # Only serve these files from the trusted checkout. No card-supplied paths,
    # worker source, file URLs or web requests are involved.
    pages = [PREVIEWS + name + ".html" for name in STUDIES]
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

    lines = ["# Approved #114 comparison images", "",
             "The browser studies use their native 640x360 mode. 2x and 3x are nearest-neighbour enlargements.",
             "Compare the settings scrollbar (active gold), skills scrollbar (disabled grey), inventory panels and HUD meters.",
             "Read only the relevant PNGs. These are references, never evidence of game behaviour.", ""]
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        context = browser.new_context(service_workers="block", reduced_motion="reduce", offline=True)
        context.route("**/*", serve)
        for name, source in zip(STUDIES, pages):
            page = context.new_page()
            page.set_default_timeout(10000)
            page.goto(ORIGIN + source)
            page.wait_for_function("() => typeof ready !== 'undefined' && ready")
            page.locator("#size" if name == "hud-06" else "#native").click()
            canvas = page.locator("canvas").first
            if name in ("skills-03", "settings-01"):
                if page.evaluate("limit() > 0") != (name == "settings-01"):
                    raise ValueError(f"{name} scrollbar state changed")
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
    dest = Path(tempfile.mkdtemp(prefix="ui-114-", dir=folder))
    subprocess.run([str(main / ".venv/bin/python"), "-I", str(Path(__file__).resolve()),
                    str(main), str(dest)], cwd=main, check=True, timeout=120)
    return dest / "references.md"


if __name__ == "__main__":
    render(Path(sys.argv[1]), Path(sys.argv[2]))
