"""Validate the read-only job's exact output, then create one unpublished draft.

The writer loads this file and the guide at the workflow SHA, never from the
game checkout or the downloaded artifact. Use only the Python standard library.
"""
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys
import zipfile

TARGETS = ("darwin-arm64", "darwin-amd64", "windows-amd64")
GO = "go version go1.27.5 linux/amd64"


def validate_inputs(version, revision):
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+-rc\.[1-9][0-9]*", version):
        raise ValueError("Expected vX.Y.Z-rc.N")
    if version == "v0.1.0-rc.1":
        raise ValueError("RC.1 is reserved")
    if not re.fullmatch("[0-9a-f]{40}", revision):
        raise ValueError("Expected a full commit SHA")


def identity(version, revision):
    return f"{version}\n{revision}\n{GO}\n".encode()


def details():
    title = os.getenv("RC_TITLE", "").strip() or "Beyond the Aetherline playtest"
    extra = os.getenv("RC_NOTES", "").strip()
    if len(title) > 100 or not title.isprintable() or title.startswith("-"):
        raise ValueError("Expected a single-line release title of at most 100 characters")
    if len(extra) > 4000:
        raise ValueError("Release notes exceed 4000 characters")
    return title, extra


def notes(version, revision, guide):
    if not guide.strip():
        raise ValueError("Empty playtest guide")
    _, extra = details()
    body = f"Build `{version}` from `{revision}`.\n\n"
    if extra:
        body += extra + "\n\n"
    return body.encode() + guide


def verify_zip(path, target, guide, stamp):
    """Read each member by its exact name without extracting paths or running it."""
    binary = "Arcane.exe" if target == "windows-amd64" else "Arcane"
    with zipfile.ZipFile(path) as archive:
        if sorted(archive.namelist()) != [binary, "PLAYTEST.md", "REVISION.txt"]:
            raise ValueError(f"Unexpected ZIP contents in {path}")
        for item in archive.infolist():
            mode = 0o100755 if item.filename == binary else 0o100644
            if item.external_attr >> 16 != mode or item.file_size > 128 * 1024**2:
                raise ValueError(f"Invalid mode or size for {item.filename}")
        if archive.read("PLAYTEST.md") != guide or archive.read("REVISION.txt") != stamp:
            raise ValueError(f"Wrong metadata in {path}")
        data = archive.read(binary)
        if not data:
            raise ValueError(f"Empty executable in {path}")
        return data


def verify_bundle(folder, version, revision, guide, digest):
    validate_inputs(version, revision)
    paths = [folder / f"Arcane-{version}-{t}.zip" for t in TARGETS]
    manifest = folder / "SHA256SUMS"
    description = folder / "notes.md"
    if set(folder.iterdir()) != {*paths, manifest, description}:
        raise ValueError("Expected three packages, checksums and notes")
    if any(p.is_symlink() or not p.is_file() for p in folder.iterdir()):
        raise ValueError("Expected regular files")
    if description.read_bytes() != notes(version, revision, guide):
        raise ValueError("Unexpected release notes")
    if hashlib.sha256(manifest.read_bytes()).hexdigest() != digest:
        raise ValueError("Manifest differs from the build job output")
    expected = "".join(f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.name}\n" for p in paths)
    if manifest.read_bytes() != expected.encode():
        raise ValueError("Wrong target set or package checksum")
    for path, target in zip(paths, TARGETS):
        verify_zip(path, target, guide, identity(version, revision))
    return [*paths, manifest]


def create(folder, version, revision, guide, digest, repo, run=subprocess.run):
    assets = verify_bundle(folder, version, revision, guide, digest)
    for endpoint, field in (("releases", "tag_name"), ("tags", "name")):
        result = run(["gh", "api", "--paginate", f"repos/{repo}/{endpoint}?per_page=100",
                      "--jq", f".[].{field}"], text=True, capture_output=True, check=True)
        if version in result.stdout.splitlines():
            raise ValueError(f"Version {version} already exists in {endpoint}")
    run(["gh", "release", "create", version, "--repo", repo, "--target", revision,
         "--draft", "--prerelease", "--latest=false", "--title", f"{details()[0]} {version}",
         "--notes-file", str(folder / "notes.md"), *map(str, assets)], check=True)


if __name__ == "__main__":
    create(Path(sys.argv[1]), os.environ["VERSION"], os.environ["REVISION"],
           Path(__file__).with_name("PLAYTEST.md").read_bytes(),
           os.environ["MANIFEST_SHA"], os.environ["GITHUB_REPOSITORY"])
