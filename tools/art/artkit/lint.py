"""The art lint: deterministic rules every asset must pass. It never writes files."""

from dataclasses import dataclass
from pathlib import Path

from PIL import Image

from artkit.assets import Asset, AssetError, find_assets, load_kinds
from artkit.context import ArtContext
from artkit.images import INTERNAL, SKELETON_KINDS, asset_frames, same_pixels, strip
from artkit.studies import render_study, study_pairs
from artkit.lua import ArtError, load_palette, load_skeleton, relative, run_sprite


@dataclass(frozen=True)
class Finding:
    path: Path
    rule: str
    message: str

    def format(self, ctx: ArtContext) -> str:
        return f"{relative(ctx, self.path)}: {self.rule}: {self.message}"


def visible_colours(data: dict) -> set[str]:
    """#rrggbb of every palette entry a visible pixel uses."""
    used = set()
    for f in data["frames"]:
        cels = f["cels"] if isinstance(f["cels"], dict) else {}
        for layer, px in cels.items():
            if layer not in INTERNAL and px:
                used.update(i for i in px if i)
    out = set()
    for i in used:
        p = data["palette"][i - 1]
        if p["a"]:
            out.add(f"#{p['r']:02x}{p['g']:02x}{p['b']:02x}")
    return out


def skeleton_rules(asset: Asset, data: dict, sk: dict) -> list[Finding]:
    """Spike 1's part checks: the canvas, frames and layers match the skeleton."""
    out = []
    if (data["w"], data["h"]) != (sk["w"], sk["h"]):
        out.append(Finding(asset.path, "skeleton-canvas",
                           f"canvas {data['w']}x{data['h']}, skeleton is {sk['w']}x{sk['h']}: use sk.sprite()"))
    if len(data["frames"]) != len(sk["frames"]):
        out.append(Finding(asset.path, "skeleton-frames",
                           f"{len(data['frames'])} frames, skeleton has {len(sk['frames'])}: use sk.sprite()"))
    for layer in data["layers"]:
        if layer not in INTERNAL and layer not in sk["order"]:
            out.append(Finding(asset.path, "skeleton-layer",
                               f"layer '{layer}' is not in the skeleton's draw order: use one of {', '.join(sk['order'])}"))
    for i, f in enumerate(data["frames"], start=1):
        cels = f["cels"] if isinstance(f["cels"], dict) else {}
        for layer in data["layers"]:
            if layer in INTERNAL:
                continue
            px = cels.get(layer)
            if not px or not any(px):
                out.append(Finding(asset.path, "skeleton-empty",
                                   f"layer '{layer}' is empty in frame {i}: draw it in every frame (sk.each)"))
    return out


def lint_asset(ctx: ArtContext, asset: Asset | AssetError, palette: dict[str, str] | None,
               kinds: dict[str, tuple[int, int]], skeleton: dict | None) -> list[Finding]:
    if isinstance(asset, AssetError):
        return [Finding(asset.path, "asset-json", asset.message)]
    if not asset.script.exists():
        return [Finding(asset.path, "script-missing", "no sprite.lua in the asset folder")]
    if asset.kind in SKELETON_KINDS and skeleton is None:
        return [Finding(asset.path, "skeleton-missing", f"kind '{asset.kind}' needs assets/skeleton.lua")]
    try:
        data = run_sprite(ctx, asset.script, seed=1)
        again = run_sprite(ctx, asset.script, seed=2)
        frames = asset_frames(ctx, asset, data)
    except ArtError as e:
        return [Finding(asset.path, "lua-error", str(e))]

    out = []
    if asset.kind not in kinds:
        out.append(Finding(asset.path, "kind-unknown",
                           f"kind '{asset.kind}' has no size in assets/kinds.json: use one of {', '.join(kinds) or '(none)'}"))
    elif (data["w"], data["h"]) != kinds[asset.kind]:
        w, h = kinds[asset.kind]
        out.append(Finding(asset.path, "kind-size",
                           f"canvas {data['w']}x{data['h']}, kind '{asset.kind}' is {w}x{h}"))

    if palette is not None:
        off = sorted(visible_colours(data) - set(palette.values()))
        if off:
            out.append(Finding(asset.path, "palette",
                               f"colours outside assets/palette.lua: {', '.join(off)}: use require(\"palette\")"))

    out += check_render(asset.script, asset.path / "render.png", strip(frames),
                        strip(asset_frames(ctx, asset, again)), "render")

    if asset.kind in SKELETON_KINDS:
        out += skeleton_rules(asset, data, skeleton)
    return out


def check_render(script: Path, png: Path, fresh: Image.Image, again: Image.Image,
                 command: str) -> list[Finding]:
    out = []
    if not same_pixels(fresh, again):
        out.append(Finding(script, "deterministic",
                           "two runs give different pixels: remove math.random and anything time-based"))
    if not png.is_file():
        out.append(Finding(png, "render-missing", f"run art.py {command} to generate {png.name}"))
        return out
    try:
        with Image.open(png, formats=["PNG"]) as committed:
            if committed.is_animated or not same_pixels(fresh, committed):
                out.append(Finding(png, "render-stale",
                                   f"{png.name} doesn't match {script.name}: run art.py {command}"))
    except OSError as e:
        out.append(Finding(png, "render-invalid", f"cannot read PNG: {e}"))
    return out


def lint_study(ctx: ArtContext, script: Path, png: Path) -> list[Finding]:
    if not script.is_file():
        return [Finding(png, "script-missing", f"add {script.name} beside {png.name}")]
    try:
        fresh = render_study(ctx, script, seed=1)
        again = render_study(ctx, script, seed=2)
    except (ArtError, OSError, ValueError) as e:
        return [Finding(script, "lua-error", str(e))]
    command = f"study {relative(ctx, script)}"
    if ctx.assets in script.parents:
        command = f"render {relative(ctx, script.parent)}"
    return check_render(script, png, fresh, again, command)


def select_assets(ctx: ArtContext, only: list[Path] | None = None) -> tuple[list, list[Path]]:
    """The assets to lint, and any requested paths that aren't assets."""
    assets = find_assets(ctx.assets)
    if only is None:
        return assets, []
    by_path = {a.path.resolve(): a for a in assets}
    wanted = [p.resolve() for p in only]
    return [by_path[p] for p in wanted if p in by_path], [p for p in wanted if p not in by_path]


def lint_all(ctx: ArtContext, only: list[Path] | None = None) -> list[Finding]:
    assets, missing = select_assets(ctx, only)
    out = [Finding(p, "not-an-asset", "no asset.json here: give the folder of an asset under assets/")
           for p in missing]
    if only is None:
        for script, png in study_pairs(ctx):
            out += lint_study(ctx, script, png)
    if not assets:
        return out
    try:
        palette = load_palette(ctx)
    except ArtError as e:
        palette = None
        out.append(Finding(ctx.assets / "palette.lua", "palette-file", str(e)))
    try:
        skeleton = load_skeleton(ctx)
    except ArtError as e:
        skeleton = None
        out.append(Finding(ctx.assets / "skeleton.lua", "skeleton-file", str(e)))
    kinds = load_kinds(ctx.assets)
    for a in assets:
        out += lint_asset(ctx, a, palette, kinds, skeleton)
    return out
