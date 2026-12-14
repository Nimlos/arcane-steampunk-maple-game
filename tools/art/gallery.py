"""Export an offline art gallery to stdout. Only run on a trusted checkout."""
import base64
import json
import sys
from pathlib import Path

from PIL import Image

import scene

from artkit.context import ArtContext
from artkit.lua import ArtError, run_sprite



def entry(ctx: ArtContext, group: str, png: Path) -> dict:
    """Pair a submitted image with its Pixelaite timeline, if present."""
    if png.resolve() != png:
        raise ArtError(f"linked image: {png}")
    with Image.open(png, formats=["PNG"]) as image:
        width, height = image.size
        image.verify()
    source = png.with_suffix(".lua")
    if group != "Studies" and png.name == "render.png":
        source = png.with_name("sprite.lua")
    durations, tags = [], []
    if source.is_file():
        if source.resolve() != source:
            raise ArtError(f"linked source: {source}")
        sprite = run_sprite(ctx, source, seed=1)
        durations = [f["duration"] for f in sprite["frames"]]
        tags = sprite["tags"]
        if (width, height) != (sprite["w"] * len(durations), sprite["h"]):
            raise ArtError(f"{png}: strip dimensions disagree with {source}")
        if any(not isinstance(ms, int) or ms <= 0 for ms in durations):
            raise ArtError(f"{source}: expected positive frame durations in ms")
        for tag in tags:
            if not 1 <= tag["from"] <= tag["to"] <= len(durations):
                raise ArtError(f"{source}: invalid frame range for {tag['name']}")
        width = sprite["w"]
    elif group == "Studies":
        raise ArtError(f"{png}: missing {source.name}")
    return dict(group=group, path=png.relative_to(ctx.root).as_posix(), w=width, h=height,
                ms=durations, tags=tags, image=base64.b64encode(png.read_bytes()).decode())


def items(ctx: ArtContext) -> list[dict]:
    """Every gallery entry in page order, with its image as base64 PNG."""
    items = []
    for group, folder in (("Studies", "docs/art/studies"), ("Concepts", "assets/concept"),
                          ("Sprites", "assets/sprites"), ("Gear", "assets/gear"),
                          ("Golden", "assets/golden")):
        for png in sorted((ctx.root / folder).rglob("*.png")):
            if png.name != "preview.png":
                items.append(entry(ctx, group, png))
    if not items:
        raise ArtError("no gallery images found")
    return items


def page(entries: list[dict], scenes=()) -> str:
    """The standalone gallery page for entries."""
    payload = json.dumps(entries, sort_keys=True).replace("<", "\\u003c")
    template = Path(__file__).with_name("gallery.html").read_text()
    links = json.dumps(scenes, sort_keys=True).replace("<", "\\u003c")
    # Insert both payloads without treating user-supplied names as placeholders.
    left, right = template.split("/*SCENES*/")
    return left.replace("/*GALLERY*/", payload) + links + right


def export(ctx: ArtContext) -> str:
    scenes = []
    for path in sorted((ctx.root / "docs/art/scenes").glob("*/scene.json")):
        try:
            bundle = scene.pack(ctx.root, path)
        except (ValueError, OSError) as exc:
            raise ArtError(f"{path}: {exc}") from exc
        scenes.append({"title": bundle["scene"]["title"], "html": scene.page(bundle)})
    return page(items(ctx), scenes)


if __name__ == "__main__":
    try:
        sys.stdout.write(export(ArtContext.from_env(Path.cwd())))
    except (ArtError, OSError, ValueError) as error:
        sys.exit(f"gallery: {error}")
