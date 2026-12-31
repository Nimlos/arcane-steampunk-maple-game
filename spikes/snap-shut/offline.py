"""Pack the private Machinist trial and matching Go runtime in one HTML file."""
import argparse
import base64
import gzip
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]


def build(output):
    runtime = Path(subprocess.check_output(["go", "env", "GOROOT"], cwd=ROOT, text=True).strip())
    template = Path(__file__).with_name("offline.html").read_text()
    with tempfile.TemporaryDirectory() as work:
        binary = Path(work) / "trial.wasm"
        subprocess.run(["go", "build", "-trimpath", "-ldflags=-s -w", "-o", binary,
                        "./spikes/snap-shut"], cwd=ROOT, check=True,
                       env={**os.environ, "GOOS": "js", "GOARCH": "wasm"})
        packed = gzip.compress(binary.read_bytes(), compresslevel=5, mtime=0)
    page = template.replace("/*GO_RUNTIME*/", (runtime / "lib/wasm/wasm_exec.js").read_text())
    output.write_text(page.replace("WASM_GZIP", base64.b64encode(packed).decode("ascii")))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    build(parser.parse_args().output)
