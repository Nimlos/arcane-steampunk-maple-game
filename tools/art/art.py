#!/usr/bin/env python3
"""The art runner: render, lint, and compare the game's pixel art.

Usage:
  art.py render <asset-dir>                 write render.png and preview.png
  art.py study <study.lua>                  render a storyboard or study beside its source
  art.py motion <source.lua> <tag> --out <file>   inspect poses, timing, ground and overlays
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
from artkit.lint import lint_all, select_assets  # noqa: E402
from artkit.lua import ArtError, run_sprite  # noqa: E402
from artkit.motion import cmd_motion  # noqa: E402
from artkit.studies import render_study, study_pairs  # noqa: E402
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


def cmd_study(ctx: ArtContext, args) -> int:
    source = Path(args.source).resolve()
    if (source.suffix != ".lua" or not source.is_file()
            or not source.is_relative_to(ctx.root / "docs/art/studies")):
        raise ArtError("give a .lua file under docs/art/studies/")
    png = source.with_suffix(".png")
    if png.is_symlink():
        raise ArtError(f"refusing to write through {png}")
    render_study(ctx, source).save(png)
    print(f"rendered {png}")
    return 0


def cmd_lint(ctx: ArtContext, args) -> int:
    only = [Path(p) for p in args.assets] or None
    assets, missing = select_assets(ctx, only)
    count = len(assets)
    studies = len(study_pairs(ctx)) if only is None else 0
    if count == 0 and not missing and not studies:
        print("no art assets")
        return 0
    findings = lint_all(ctx, only)
    for f in findings:
        print(f.format(ctx))
    if findings:
        print(f"art lint failed: {len(findings)} finding(s)")
        return 1
    extra = f", {studies} studies" if studies else ""
    print(f"art lint passed ({count} assets{extra})")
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
    p = sub.add_parser("study")
    p.add_argument("source")
    p.set_defaults(fn=cmd_study)
    p = sub.add_parser("motion")
    p.add_argument("source")
    p.add_argument("tag")
    p.add_argument("--out", required=True)
    p.add_argument("--scale", type=int, choices=range(1, 9), default=1)
    p.add_argument("--floor", type=int, help="first row below the soles")
    p.add_argument("--travel", type=int, default=0, help="signed horizontal pixels per pose")
    p.add_argument("--overlay", nargs=2, metavar=("SOURCE", "TAG"))
    p.add_argument("--offset", nargs=2, type=int, default=(0, 0), metavar=("X", "Y"))
    p.add_argument("--start", type=int, default=1, help="first actor pose for the overlay (one-based)")
    p.set_defaults(fn=cmd_motion)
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
