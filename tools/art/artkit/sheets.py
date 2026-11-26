"""Comparison sheets: a new sprite next to the golden set, for critique and review."""

from PIL import Image, ImageDraw

from artkit.assets import Asset, find_assets
from artkit.context import ArtContext
from artkit.images import SKELETON_KINDS, asset_frames, composite, layer_frames
from artkit.lua import ArtError, load_skeleton, run_sprite

SHEET_BG = (48, 48, 56, 255)
LIGHT_BG = (214, 208, 196, 255)   # for reading pixels at 4x
GAME_BG = (70, 92, 84, 255)       # a game-like background for 1x to 3x
TEXT = (230, 230, 230, 255)
BIG, PAD, LINE = 4, 12, 14


def references(ctx: ArtContext, asset: Asset) -> list[tuple[str, list[Image.Image]]]:
    """Golden assets of the same pole (or 'both'), as (name, frames). Broken ones are left out."""
    out = []
    golden = ctx.assets / "golden"
    for ref in find_assets(ctx.assets):
        if not isinstance(ref, Asset) or golden not in ref.path.parents:
            continue
        if ref.path.resolve() == asset.path.resolve() or ref.pole not in {asset.pole, "both"}:
            continue
        try:
            out.append((ref.path.name, asset_frames(ctx, ref, run_sprite(ctx, ref.script))))
        except ArtError:
            continue
    return out


def on_bg(img: Image.Image, scale: int, bg) -> Image.Image:
    w, h = img.size
    out = Image.new("RGBA", (w * scale, h * scale), bg)
    out.alpha_composite(img.resize((w * scale, h * scale), Image.NEAREST))
    return out


class Sheet:
    """Rows of labelled images, laid out top to bottom."""

    def __init__(self, title: str):
        self.rows: list[tuple[str, list[Image.Image]]] = []
        self.title = title

    def row(self, label: str, images: list[Image.Image]):
        self.rows.append((label, images))

    def build(self) -> Image.Image:
        widths = [sum(i.width + PAD for i in imgs) + PAD for _, imgs in self.rows]
        height = PAD + LINE + sum(LINE + max(i.height for i in imgs) + PAD for _, imgs in self.rows)
        sheet = Image.new("RGBA", (max(widths + [480]), height), SHEET_BG)
        d = ImageDraw.Draw(sheet)
        d.text((PAD, PAD), self.title, fill=TEXT)
        y = PAD + LINE
        for label, imgs in self.rows:
            d.text((PAD, y), label, fill=TEXT)
            y += LINE
            x = PAD
            for img in imgs:
                sheet.alpha_composite(img, (x, y))
                x += img.width + PAD
            y += max(i.height for i in imgs) + PAD
        return sheet


def worn_frames(ctx: ArtContext, asset: Asset, data: dict) -> tuple[list[Image.Image], str]:
    """The asset worn on the golden body, in skeleton order, with a note on what is shown."""
    sk = load_skeleton(ctx)
    layers = [layer_frames(data)]
    note = "worn on the golden body"
    body_dir = ctx.assets / "golden" / "body"
    if asset.kind == "body":
        note = "the golden body"
    elif (body_dir / "sprite.lua").exists():
        try:
            layers.insert(0, layer_frames(run_sprite(ctx, body_dir / "sprite.lua")))
        except ArtError as e:
            note = f"no golden body: {e}"
    else:
        note = "no golden body: assets/golden/body is missing"
    order = sk["order"] if sk else None
    return composite(layers, order, len(data["frames"]), (data["w"], data["h"])), note


def comparison_sheet(ctx: ArtContext, asset: Asset, data: dict) -> Image.Image:
    name = f"{asset.path.name} ({asset.kind}, {asset.pole})"
    sheet = Sheet(name)
    if asset.kind in SKELETON_KINDS:
        frames, note = worn_frames(ctx, asset, data)
        sheet.row(f"every frame at {BIG}x, {note}", [on_bg(f, BIG, LIGHT_BG) for f in frames])
        sheet.row("frame 1 at 1x, 2x and 3x", [on_bg(frames[0], s, GAME_BG) for s in (1, 2, 3)])
        return sheet.build()
    frames = asset_frames(ctx, asset, data)
    sheet.row(f"{asset.path.name} at {BIG}x and 1x", [on_bg(frames[0], BIG, LIGHT_BG), on_bg(frames[0], 1, GAME_BG)])
    refs = references(ctx, asset)
    if not refs:
        sheet.row(f"no golden assets for pole '{asset.pole}' yet", [Image.new("RGBA", (1, 1), SHEET_BG)])
    for ref_name, ref_frames in refs:
        sheet.row(f"golden: {ref_name} at {BIG}x and 1x",
                  [on_bg(ref_frames[0], BIG, LIGHT_BG), on_bg(ref_frames[0], 1, GAME_BG)])
    return sheet.build()
