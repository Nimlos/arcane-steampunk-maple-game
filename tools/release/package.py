"""Build the exact Git tree into verified desktop ZIPs. No GitHub token needed."""
import hashlib
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

from draft import GO, TARGETS, identity, notes, validate_inputs, verify_zip

HERE = Path(__file__).resolve().parent


def validate(version, revision):
    validate_inputs(version, revision)
    kind = subprocess.check_output(["git", "cat-file", "-t", revision], text=True).strip()
    if kind != "commit":
        raise ValueError("Expected a commit object")
    subprocess.run(["git", "merge-base", "--is-ancestor", revision, "refs/remotes/origin/main"],
                   check=True)


def required_art(root, profile):
    """Use only the selected game tree. Never import artwork from a later commit."""
    ui = root / "internal/uiparts"
    if profile == "legacy" and not ui.exists():
        return {}
    if profile != "brass":
        raise ValueError("Choose brass for artwork builds or legacy for pre-art games")
    sheet = ui / "brass-ui.png"
    approved = root / "docs/art/studies/brass-ui/ui.png"
    data = sheet.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n") or data != approved.read_bytes():
        raise ValueError("Brass sheet differs from the selected study")
    return {sheet.name: data}


def verify_art(binary, art):
    for name, data in art.items():
        if data not in binary:
            raise ValueError(f"Missing embedded artwork: {name}")
        print(f"Verified {name} sha256={hashlib.sha256(data).hexdigest()}")


def package(version, revision, dest):
    validate(version, revision)
    if subprocess.check_output(["go", "version"], text=True).strip() != GO:
        raise ValueError(f"Build with {GO}")
    dest.mkdir()
    guide = (HERE / "PLAYTEST.md").read_bytes()
    stamp = identity(version, revision)
    sums = []
    with tempfile.TemporaryDirectory() as work:
        root = Path(work)
        archive = root / "source.tar"
        subprocess.run(["git", "archive", "-o", archive, revision], check=True)
        subprocess.run(["tar", "-xf", archive], cwd=root, check=True)
        profile = os.getenv("RC_ART", "brass" if (root / "internal/uiparts").exists() else "legacy")
        art = required_art(root, profile)
        for target in TARGETS:
            system, arch = target.split("-")
            binary = root / ("Arcane.exe" if system == "windows" else "Arcane")
            flags = f"-X 'main.playtestBuild={version} {revision}'"
            if system == "windows":
                flags = "-H=windowsgui " + flags
            subprocess.run(["go", "build", "-trimpath", "-buildvcs=false", f"-ldflags={flags}",
                            "-o", binary, "./cmd/game"], cwd=root, check=True,
                           env=dict(os.environ, GOOS=system, GOARCH=arch, CGO_ENABLED="0", GOWORK="off"))
            path = dest / f"Arcane-{version}-{target}.zip"
            with zipfile.ZipFile(path, "x", zipfile.ZIP_DEFLATED) as z:
                for name, data in [(binary.name, binary.read_bytes()), ("PLAYTEST.md", guide),
                                   ("REVISION.txt", stamp)]:
                    info = zipfile.ZipInfo(name)
                    info.external_attr = (0o100755 if name == binary.name else 0o100644) << 16
                    z.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED)
            extracted = verify_zip(path, target, guide, stamp)
            verify_art(extracted, art)
            if extracted != binary.read_bytes():
                raise ValueError(f"Binary changed during packaging: {path}")
            check = root / "extracted"
            check.write_bytes(extracted)
            subprocess.run(["go", "run", HERE / "verify.go", target, check], check=True, cwd=HERE)
            sums.append(f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}\n")
    (dest / "SHA256SUMS").write_text("".join(sums))
    (dest / "notes.md").write_bytes(notes(version, revision, guide))


if __name__ == "__main__":
    package(sys.argv[1], sys.argv[2], Path(sys.argv[3]))
