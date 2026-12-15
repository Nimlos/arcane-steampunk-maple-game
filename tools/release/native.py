"""Run only on the matching OS in a read-only job without repository credentials."""
import os
from pathlib import Path
import subprocess

from draft import TARGETS, identity, verify_bundle, verify_zip
from visual import compare


def main():
    version, revision, target = (os.environ[key] for key in ("VERSION", "REVISION", "TARGET"))
    guide = Path(__file__).with_name("PLAYTEST.md").read_bytes()
    assets = verify_bundle(Path("packages"), version, revision, guide, os.environ["MANIFEST_SHA"])
    package = assets[TARGETS.index(target)]
    data = verify_zip(package, target, guide, identity(version, revision))
    folder = Path("captures").resolve()
    folder.mkdir()
    program = folder / ("Arcane.exe" if target == "windows-amd64" else "Arcane")
    program.write_bytes(data)
    program.chmod(0o755)
    subprocess.run([program, "--release-screenshots", folder], cwd=folder, timeout=60, check=True)
    compare(folder, Path("reference"), tolerance=2)


if __name__ == "__main__":
    main()
