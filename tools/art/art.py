#!/usr/bin/env python3
"""The art runner: render, lint, and compare the game's pixel art.

Usage:
  art.py render <asset-dir>                 write render.png and preview.png
  art.py lint [<asset-dir>...]              check every asset (or the given ones); writes nothing
  art.py preview <asset-dir> --out <file>   write only the comparison sheet, to <file>
  art.py concept <concept-dir>              render a watercolor concept sheet

An asset is a folder under assets/ with an asset.json and a sprite.lua.
"""

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from artkit.assets import Asset, AssetError, read_asset  # noqa: E402
from artkit.context import ArtContext  # noqa: E402
from artkit.images import asset_frames, strip  # noqa: E402
from artkit.lua import ArtError, run_sprite  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]


def load_asset(path: str) -> Asset:
    a = read_asset(Path(path).resolve())
    if isinstance(a, AssetError):
        raise ArtError(f"{a.path}: {a.message}")
    return a


def cmd_render(ctx: ArtContext, args) -> int:
    asset = load_asset(args.asset)
    frames = asset_frames(ctx, asset, run_sprite(ctx, asset.script))
    strip(frames).save(asset.path / "render.png")
    print(f"rendered {asset.path}")
    return 0


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", default=str(ROOT), help=argparse.SUPPRESS)
    sub = parser.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("render")
    p.add_argument("asset")
    p.set_defaults(fn=cmd_render)
    args = parser.parse_args(argv)
    ctx = ArtContext.from_env(Path(args.root))
    try:
        return args.fn(ctx, args)
    except ArtError as e:
        print(f"art: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
