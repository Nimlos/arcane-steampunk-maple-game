"""Pack Drop the Keel and its matching Go runtime as a private offline playtest."""
import argparse
import base64
import gzip
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]


def build(output, portrait=None):
    runtime = Path(subprocess.check_output(["go", "env", "GOROOT"], cwd=ROOT, text=True).strip())
    page = Path(__file__).with_name("offline.html").read_text()
    if portrait:
        image = portrait.read_bytes()
        if not image.startswith(b"\x89PNG\r\n\x1a\n"):
            raise ValueError("The optional Codex portrait must be a PNG")
        art = base64.b64encode(image).decode("ascii")
        page = page.replace("<!--PORTRAIT-->", f'<img alt="" src="data:image/png;base64,{art}">')
    with tempfile.TemporaryDirectory() as work:
        binary = Path(work) / "vanguard.wasm"
        subprocess.run(["go", "build", "-trimpath", "-ldflags=-s -w", "-o", binary,
                        "./spikes/drop-the-keel"], cwd=ROOT, check=True,
                       env={**os.environ, "GOOS": "js", "GOARCH": "wasm"})
        packed = gzip.compress(binary.read_bytes(), compresslevel=5, mtime=0)
    page = page.replace("/*GO_RUNTIME*/", (runtime / "lib/wasm/wasm_exec.js").read_text())
    output.write_text(page.replace("WASM_GZIP", base64.b64encode(packed).decode("ascii")))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--portrait", type=Path, help="Local Vanguard Codex study (optional PNG)")
    args = parser.parse_args()
    build(args.output, args.portrait)
