#!/usr/bin/env python3
"""Export a study's frame durations and tags as JSON for the offline atlas packer.

Usage: export_timing.py <study.lua> <out.json> [--root <repo>]
"""
import argparse
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from artkit.context import ArtContext  # noqa: E402
from artkit.lua import run_sprite  # noqa: E402


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("source")
    p.add_argument("out")
    p.add_argument("--root", default=str(Path(__file__).resolve().parents[2]))
    a = p.parse_args()
    ctx = ArtContext.from_env(Path(a.root))
    sprite = run_sprite(ctx, Path(a.source).resolve(), seed=1)
    data = {
        "frameW": sprite["w"],
        "frameH": sprite["h"],
        "durationsMs": [f["duration"] for f in sprite["frames"]],
        "tags": [{"name": t["name"], "from": t["from"], "to": t["to"]} for t in sprite["tags"]],
    }
    Path(a.out).write_text(json.dumps(data, separators=(",", ":")) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
