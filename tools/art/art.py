#!/usr/bin/env python3
"""The art runner: render, lint, and compare the game's pixel art.

Usage:
  art.py render <asset-dir>                 write render.png and preview.png
  art.py lint [<asset-dir>...]              check every asset (or the given ones); writes nothing
  art.py preview <asset-dir> --out <file>   write only the comparison sheet, to <file>
  art.py concept <concept-dir>              render a watercolor concept sheet

An asset is a folder under assets/ with an asset.json and a sprite.lua.

--root <repo> runs this checkout's runner against another checkout, such as a
factory worktree. pixelaite's px.lua comes from $PIXELAITE_PX, else from this
checkout's tools/pixelaite submodule.
"""

import argparse
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from artkit.assets import Asset, AssetError, read_asset  # noqa: E402
from artkit.concept import render_concept  # noqa: E402
from artkit.context import ArtContext  # noqa: E402
from artkit.images import asset_frames, strip  # noqa: E402
from artkit.assets import find_assets  # noqa: E402
from artkit.lint import lint_all  # noqa: E402
from artkit.lua import ArtError, run_sprite  # noqa: E402
from artkit.sheets import comparison_sheet  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]


def load_asset(path: str) -> Asset:
    a = read_asset(Path(path).resolve())
    if isinstance(a, AssetError):
        raise ArtError(f"{a.path}: {a.message}")
    return a


def cmd_render(ctx: ArtContext, args) -> int:
    asset = load_asset(args.asset)
    data = run_sprite(ctx, asset.script)
    strip(asset_frames(ctx, asset, data)).save(asset.path / "render.png")
    comparison_sheet(ctx, asset, data).save(asset.path / "preview.png")
    print(f"rendered {asset.path}")
    return 0


def cmd_preview(ctx: ArtContext, args) -> int:
    asset = load_asset(args.asset)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    comparison_sheet(ctx, asset, run_sprite(ctx, asset.script)).save(out)
    print(f"wrote {out}")
    return 0


def cmd_lint(ctx: ArtContext, args) -> int:
    only = [Path(p) for p in args.assets] or None
    count = len(find_assets(ctx.assets)) if only is None else len(only)
    if count == 0:
        print("no art assets")
        return 0
    findings = lint_all(ctx, only)
    for f in findings:
        print(f.format(ctx))
    if findings:
        print(f"art lint failed: {len(findings)} finding(s)")
        return 1
    print(f"art lint passed ({count} assets)")
    return 0


def cmd_concept(ctx: ArtContext, args) -> int:
    render_concept(ctx, Path(args.concept))
    print(f"rendered {Path(args.concept).resolve()}")
    return 0


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", default=str(ROOT), help="the repo whose assets/ to work on (default: this checkout)")
    sub = parser.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("render")
    p.add_argument("asset")
    p.set_defaults(fn=cmd_render)
    p = sub.add_parser("preview")
    p.add_argument("asset")
    p.add_argument("--out", required=True)
    p.set_defaults(fn=cmd_preview)
    p = sub.add_parser("concept")
    p.add_argument("concept")
    p.set_defaults(fn=cmd_concept)
    p = sub.add_parser("lint")
    p.add_argument("assets", nargs="*")
    p.set_defaults(fn=cmd_lint)
    args = parser.parse_args(argv)
    os.environ.setdefault("PIXELAITE_PX", str(ROOT / "tools/pixelaite/px/px.lua"))
    ctx = ArtContext.from_env(Path(args.root))
    try:
        return args.fn(ctx, args)
    except ArtError as e:
        print(f"art: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
