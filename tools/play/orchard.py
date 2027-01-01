"""Pack the same Caelbridge game and Go's matching browser runtime for local review."""
import argparse
import base64
import gzip
import json
import os
from pathlib import Path
import subprocess
import tempfile


def main():
    root = Path(__file__).resolve().parents[2]
    sites = json.loads((root / "data/routes/hunts/index.json").read_text())
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--start", choices=("world","station", "terminal", "landing", "current", "ferns", "reedbank", "machinist", "orchard", "sluice", *sites), default="orchard")
    parser.add_argument("--desk-cover", type=Path, help="PNG for a download page when served on the private desk")
    parser.add_argument("--private-machinist-audio", action="store_true",
                        help="include the prepared game effects for a private studio review")
    args = parser.parse_args()
    tags = ["-tags=machiniststudio"] if args.private_machinist_audio else []
    goroot = subprocess.check_output(["go", "env", "GOROOT"], cwd=root, text=True)
    runtime = Path(goroot.strip()) / "lib/wasm/wasm_exec.js"
    template = Path(__file__).with_suffix(".html").read_text(encoding="utf-8")
    with tempfile.TemporaryDirectory() as work:
        binary = Path(work) / "game.wasm"
        subprocess.run(["go", "build", *tags, "-trimpath", "-ldflags=-s -w", "-o", binary,
                        "./cmd/game"], cwd=root, env={**os.environ, "GOOS": "js", "GOARCH": "wasm"},
                       check=True)
        blob = gzip.compress(binary.read_bytes(), compresslevel=5, mtime=0)
    brand = root / "cmd/game/brand"
    for token, name in (("GAME_ICON", "compass.png"), ("GAME_LOGO", "leap.png")):
        template = template.replace(token, base64.b64encode((brand / name).read_bytes()).decode("ascii"))
    template = template.replace("START_ROOM", args.start)
    if args.start == "world":
        # The forest uses stable atlas IDs for travel and art slugs for practice.
        rooms = json.loads((root / "data/world/routes.json").read_text())["rooms"]
        labels = {room["id"]: room["label"] for room in rooms if room.get("scene") in sites}
    else:
        labels = {slug: site["label"] for slug, site in sites.items()}
    labels = dict(sorted(labels.items(), key=lambda item: item[1].casefold()))
    template = template.replace("HUNT_LABELS", json.dumps(labels).replace("<", r"\u003c"))
    cover = ""
    if args.desk_cover:
        png = args.desk_cover.read_bytes()
        if not png.startswith(b"\x89PNG\r\n\x1a\n"):
            parser.error("--desk-cover needs a PNG")
        cover = "data:image/png;base64," + base64.b64encode(png).decode("ascii")
    template = template.replace("DESK_COVER", cover)
    page = template.replace("/*GO_RUNTIME*/", runtime.read_text(encoding="utf-8"))
    args.output.write_text(page.replace("WASM_GZIP", base64.b64encode(blob).decode("ascii")),
                           encoding="utf-8")


if __name__ == "__main__":
    main()
