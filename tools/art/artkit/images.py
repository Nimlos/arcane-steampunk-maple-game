"""Turning exported sprite data into frames, composites, and strips."""

from PIL import Image

from artkit.assets import Asset
from artkit.context import ArtContext
from artkit.lua import load_skeleton

INTERNAL = {"_frame"}
SKELETON_KINDS = {"body", "gear"}


def layer_frames(data: dict) -> dict[str, list[Image.Image]]:
    """{layer: [one image per frame]} for the sprite's real layers, in creation order."""
    w, h = data["w"], data["h"]
    pal = [(0, 0, 0, 0)] + [(p["r"], p["g"], p["b"], p["a"]) for p in data["palette"]]
    out = {}
    for layer in data["layers"]:
        if layer in INTERNAL:
            continue
        imgs = []
        for f in data["frames"]:
            cels = f["cels"] if isinstance(f["cels"], dict) else {}
            img = Image.new("RGBA", (w, h))
            px = cels.get(layer)
            if px:
                img.putdata([pal[i] for i in px])
            imgs.append(img)
        out[layer] = imgs
    return out


def composite(layer_sets: list[dict[str, list[Image.Image]]], order: list[str] | None,
              n_frames: int, size: tuple[int, int]) -> list[Image.Image]:
    """Stack layers per frame: in `order` when given, else in insertion order.

    When two sets share a layer name (boots drawn on the body's legs), both are
    drawn, the earlier set first, so gear lands on the body instead of replacing it.
    """
    layers: dict[str, list[list[Image.Image]]] = {}
    for s in layer_sets:
        for name, imgs in s.items():
            layers.setdefault(name, []).append(imgs)
    names = [n for n in order if n in layers] if order is not None else list(layers)
    frames = []
    for i in range(n_frames):
        img = Image.new("RGBA", size)
        for name in names:
            for imgs in layers[name]:
                if i < len(imgs):
                    img.alpha_composite(imgs[i])
        frames.append(img)
    return frames


def asset_frames(ctx: ArtContext, asset: Asset, data: dict) -> list[Image.Image]:
    """The asset's frames: skeleton layer order for body and gear, creation order otherwise."""
    order = None
    if asset.kind in SKELETON_KINDS:
        sk = load_skeleton(ctx)
        order = sk["order"] if sk else None
    return composite([layer_frames(data)], order, len(data["frames"]), (data["w"], data["h"]))


def strip(frames: list[Image.Image]) -> Image.Image:
    """Frames left to right at 1x."""
    w, h = frames[0].size
    out = Image.new("RGBA", (w * len(frames), h))
    for i, f in enumerate(frames):
        out.paste(f, (i * w, 0))
    return out


def same_pixels(a: Image.Image, b: Image.Image) -> bool:
    return a.size == b.size and a.convert("RGBA").tobytes() == b.convert("RGBA").tobytes()
