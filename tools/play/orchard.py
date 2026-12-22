"""Pack the same Caelbridge game and Go's matching browser runtime for local review."""
import argparse
import base64
import gzip
import os
from pathlib import Path
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--start", choices=("station", "terminal", "landing", "current", "reedbank", "orchard", "sluice"), default="orchard")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    goroot = subprocess.check_output(["go", "env", "GOROOT"], cwd=root, text=True)
    runtime = Path(goroot.strip()) / "lib/wasm/wasm_exec.js"
    template = Path(__file__).with_suffix(".html").read_text(encoding="utf-8")
    with tempfile.TemporaryDirectory() as work:
        binary = Path(work) / "game.wasm"
        subprocess.run(["go", "build", "-trimpath", "-ldflags=-s -w", "-o", binary,
                        "./cmd/game"], cwd=root, env={**os.environ, "GOOS": "js", "GOARCH": "wasm"},
                       check=True)
        blob = gzip.compress(binary.read_bytes(), compresslevel=5, mtime=0)
    template = template.replace("START_ROOM", args.start)
    page = template.replace("/*GO_RUNTIME*/", runtime.read_text(encoding="utf-8"))
    args.output.write_text(page.replace("WASM_GZIP", base64.b64encode(blob).decode("ascii")),
                           encoding="utf-8")


if __name__ == "__main__":
    main()
