"""A study is a Pixelaite script paired with a same-name native-scale PNG."""
from pathlib import Path

from PIL import Image

from artkit.context import ArtContext
from artkit.images import composite, layer_frames, strip
from artkit.lua import ArtError, run_sprite


def study_pairs(ctx: ArtContext) -> list[tuple[Path, Path]]:
    """Discover both halves. Pixel concepts use sprite.lua and render.png."""
    pairs = set()
    for path in (ctx.root / "docs/art/studies").rglob("*"):
        if path.suffix.lower() == ".lua":
            pairs.add((path, path.with_suffix(".png")))
        elif path.suffix.lower() == ".png":
            pairs.add((path.with_suffix(".lua"), path))
    for folder in (ctx.assets / "concept").glob("*/"):
        script, png = folder / "sprite.lua", folder / "render.png"
        if script.exists() or (png.exists() and not (folder / "paint.js").exists()):
            pairs.add((script, png))
    return sorted(pairs)


def render_study(ctx: ArtContext, source: Path, seed: int = 1) -> Image.Image:
    data = run_sprite(ctx, source, seed=seed)
    if not data["frames"]:
        raise ArtError("study has no frames")
    frames = composite([layer_frames(data)], None, len(data["frames"]), (data["w"], data["h"]))
    return strip(frames)
