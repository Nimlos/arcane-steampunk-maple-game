"""Verify a directory of stereo masters against the studio delivery."""
import argparse
import hashlib
import json
from pathlib import Path
import wave


def verify(root, entry):
    path = root / entry["file"]
    with path.open("rb") as stream:
        digest = hashlib.sha256()
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    if digest.hexdigest() != entry["sha256"]:
        raise ValueError(f"{path}: wrong master for {entry['revision']}")
    with wave.open(str(path), "rb") as audio:
        if (audio.getnchannels(), audio.getsampwidth(), audio.getframerate(),
                audio.getnframes()) != (2, 2, 44100, entry["frames"]):
            raise ValueError(f"{path}: unexpected PCM format or frame count")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--studio", action="store_true",
                        help="also require the private studio masters")
    args = parser.parse_args()
    manifest = Path(__file__).resolve().parents[2] / "docs/audio/masters.json"
    for entry in json.loads(manifest.read_text(encoding="utf-8")):
        if entry.get("studio_only") and not args.studio:
            print(f"{entry['revision']} skipped (studio archive)")
            continue
        try:
            verify(args.directory, entry)
        except (OSError, ValueError, EOFError, wave.Error) as exc:
            parser.error(str(exc))
        print(f"{entry['revision']} OK ({entry['status']})")


if __name__ == "__main__":
    main()
