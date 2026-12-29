"""Verify one local make macos output and capture HUD evidence from its source."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from PIL import Image, ImageChops


def output(*args, **kwargs):
    return subprocess.check_output(args, text=True, **kwargs).strip()


def check_binaries(src, build, work):
    """Match both binaries to an independent build and collect the linked notices."""
    fonts = src / "internal/uiparts/fonts"
    notices = [fonts / "COPYRIGHT-fonts-liberation.txt",
               Path(output("go", "env", "GOROOT", cwd=src)) / "LICENSE"]
    modules = {}
    for arch in ("arm64", "amd64"):
        env = dict(os.environ, GOOS="darwin", GOARCH=arch, CGO_ENABLED="0", GOWORK="off")
        binary = build / f"game-darwin-{arch}"
        rebuilt = work / "rebuilt"
        subprocess.run(["go", "build", "-trimpath", "-buildvcs=false", "-o", rebuilt,
                        "./cmd/game"], cwd=src, env=env, check=True)
        data = binary.read_bytes()
        if data != rebuilt.read_bytes():
            raise ValueError(f"{arch} differs from a rebuild of {build.name}")
        if (fonts / "LiberationSerif-Bold.ttf").read_bytes() not in data:
            raise ValueError(f"{arch} missing Liberation Serif")
        listing = output("go", "list", "-deps", "-f",
                         "{{with .Module}}{{if .Version}}{{.Path}}@{{.Version}} {{.Dir}}{{end}}{{end}}",
                         "./cmd/game", cwd=src, env=env)
        for line in listing.splitlines():
            if line:
                key, path = line.split(" ", 1)
                modules[key] = Path(path)
    if not modules:
        raise ValueError("No dependencies found")
    for path in sorted(modules.values()):
        notices.append(path / "LICENSE")
        notices.extend(sorted(path.glob("NOTICE*")))
    parts = []
    for path in notices:
        text = path.read_text()
        if not text.strip():
            raise ValueError(f"Empty notice {path}")
        label = next((name for name, folder in modules.items() if folder == path.parent),
                     "Liberation Serif" if path.parent == fonts else "Go")
        parts.append(f"{label} / {path.name}\n\n{text}")
    (build / "NOTICES.txt").write_text("\n\n".join(parts))
    return (f"Both binaries reproduced exactly. Collected {len(notices)} notices for "
          f"{len(modules)} modules, Go and Liberation Serif.")


def tap(key):
    return [{"press": key}, {"advance": 1}, {"release": key}, {"advance": 1}]


def scripts(src):
    # Reuse the live Glasswater approach, through the first hit.
    steps = json.loads((src / "scenarios/hud-pipe-640x360.json").read_text())["steps"]
    # Switch on the illustrated view during the existing 30 idle ticks.
    pump = tap("key:V") + [{"advance": 28}] + steps[1:steps.index({"snapshot": "hit"}) + 1]
    pump += tap("key:Digit8") + [{"snapshot": "warning-100"}]
    for strength in (50, 0):
        pump += tap("gamepad:X") + [{"snapshot": f"warning-{strength}"}]
    yield "pump", pump
    yield "reedbank", [{"advance": 30}, {"press": "key:ArrowRight"}, {"advance": 101},
                       {"release": "key:ArrowRight"}, {"press": "key:J"}, {"advance": 9},
                       {"snapshot": "reedbank-attack"}]


def capture(src, work, frames):
    host, guest = work / "host", work / "guest"
    subprocess.run(["go", "build", "-o", host, "."], cwd=src / "factory/capture", check=True)
    subprocess.run(["go", "build", "-tags", "ebitenginevmguest", "-o", guest, "./cmd/game"],
                   cwd=src, check=True)
    names = []
    for route, steps in scripts(src):
        names.extend(step["snapshot"] for step in steps if "snapshot" in step)
        for k in (1, 2, 3):
            folder = frames / f"{k}x"
            folder.mkdir(exist_ok=True)
            script = folder / f"{route}.json"
            script.write_text(json.dumps({"card": 323, "criterion": "Combat HUD and warning",
                                          "screen": [640*k, 360*k], "steps": steps}, indent=2))
            subprocess.run([host, "-scenario", script, "-out", folder, "-sock", work / "s",
                            "-env", f"ARCANE_EXPEDITION={route}", "--", guest], cwd=src, check=True)
    for name in names:
        ref = Image.open(frames / "1x" / f"{name}.png").convert("RGB")
        if ref.size != (640, 360) or ref.getbbox() is None:
            raise ValueError(f"Invalid native frame {name}")
        for k in (2, 3):
            actual = Image.open(frames / f"{k}x" / f"{name}.png").convert("RGB")
            expected = ref.resize((640*k, 360*k), Image.Resampling.NEAREST)
            if actual.size != expected.size or ImageChops.difference(expected, actual).getbbox():
                raise ValueError(f"{name} differs at {k}x")
    mask = Image.open(src / "internal/combathud/assets/warning.png").convert("RGBA")
    points = [(x, y+148) for y in range(mask.height) for x in range(mask.width)
              if mask.getpixel((x, y))[3] == 255]
    warnings = [Image.open(frames / "1x" / f"warning-{v}.png").convert("RGB") for v in (100, 50, 0)]
    if not points or len({tuple(im.getpixel(p) for p in points) for im in warnings}) != 1:
        raise ValueError("Enemy warning changed with player effects")
    if len({im.tobytes() for im in warnings}) != 3:
        raise ValueError("Expected three different effects frames")
    return (f"{len(names)*3} frames captured at 1×, 2× and 3×. "
            f"All {len(points)} opaque warning pixels match at 100%, 50% and 0% effects.")


def verify(build):
    build = build.resolve(strict=True)
    revision = build.name
    evidence = build.parent / f"evidence-{revision}"
    evidence.mkdir(exist_ok=True)
    manifest = evidence / "SHA256SUMS"
    manifest.unlink(missing_ok=True)
    report = evidence / "results.md"
    subprocess.run(["go", "run", "./cmd/candidate", "-build", build, "-regress",
                    "-report", report], check=True)
    with tempfile.TemporaryDirectory(prefix="mac323-", dir="/tmp") as tmp:
        work = Path(tmp)
        src = work / "source"
        src.mkdir()
        subprocess.run(["git", "archive", "-o", work / "tree.tar", revision], check=True)
        subprocess.run(["tar", "-xf", work / "tree.tar", "-C", src], check=True)
        binaries = check_binaries(src, build, work)
        hud = capture(src, work, evidence)
    with report.open("a") as summary:
        summary.write(f"\n## Rebuild and HUD checks\n\n{binaries}\n\n{hud}\n")
    print(binaries, hud)
    files = [*sorted(evidence.glob("*x/*.png")), *sorted(evidence.glob("*x/*.json")),
             report, build / "NOTICES.txt", build / "build.json", *sorted(build.glob("game-darwin-*"))]
    manifest.write_text("".join(
        f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {os.path.relpath(p, evidence)}\n" for p in files))
    print(evidence)


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
