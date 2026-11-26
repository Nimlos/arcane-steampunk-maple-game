#!/usr/bin/env python3
"""Build the layered character spike.

Runs every part script in art/ (body.lua, hat.lua, ...) with pixelaite's px.lua, checks it
against the shared skeleton, and writes:

  game/assets/<part>/<layer>.png   one sheet per layer, frames left to right
  game/assets/manifest.json        canvas, frames, tags, draw order, parts, anchors
  previews/<part>.png              the part worn on the body, every frame, for critique
  previews/all.png                 every part together

Usage: ../../.venv/bin/python build.py
"""
import hashlib
import json
import sys
from pathlib import Path

from lupa import lua54
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ART = HERE / "art"
OUT = HERE / "game" / "assets"
PREVIEWS = HERE / "previews"
PX_LUA = HERE.parent.parent / "tools" / "pixelaite" / "px" / "px.lua"
INTERNAL = {"_frame"}


def lua_to_py(v):
    if lua54.lua_type(v) == "table":
        keys = list(v.keys())
        if keys and all(isinstance(k, int) for k in keys):
            return [lua_to_py(v[k]) for k in sorted(keys)]
        if not keys:
            return []
        return {k: lua_to_py(v[k]) for k in keys}
    return v


def new_runtime():
    lua = lua54.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().px = lua.execute(PX_LUA.read_text())
    lua.execute(f'package.path = "{ART.as_posix()}/?.lua;" .. package.path')
    return lua


def run_part(script: Path) -> dict:
    lua = new_runtime()
    try:
        sprite = lua.execute(script.read_text())
    except lua54.LuaError as e:
        raise SystemExit(f"Lua error in {script.name}:\n{e}")
    return lua_to_py(sprite.export(sprite))


def load_skeleton() -> dict:
    lua = new_runtime()
    sk = lua.eval('(require("skeleton"))')
    frames = lua_to_py(sk.frames)
    return {
        "w": sk.W, "h": sk.H,
        "order": lua_to_py(sk.order),
        "frames": frames,
        "tags": lua_to_py(sk.tags),
        "anchors": [lua_to_py(sk.anchors(f)) for f in range(1, len(frames) + 1)],
    }


def check(name: str, data: dict, sk: dict) -> list[str]:
    """Rules every part must pass. Returns a list of failures."""
    errors = []
    if (data["w"], data["h"]) != (sk["w"], sk["h"]):
        errors.append(f"{name}: canvas {data['w']}x{data['h']}, skeleton is {sk['w']}x{sk['h']}")
    if len(data["frames"]) != len(sk["frames"]):
        errors.append(f"{name}: {len(data['frames'])} frames, skeleton has {len(sk['frames'])}")
    for layer in data["layers"]:
        if layer not in INTERNAL and layer not in sk["order"]:
            errors.append(f"{name}: layer '{layer}' is not in skeleton.order")
    for i, f in enumerate(data["frames"], start=1):
        cels = f["cels"] if isinstance(f["cels"], dict) else {}
        for layer in data["layers"]:
            if layer in INTERNAL:
                continue
            px = cels.get(layer)
            if not px or not any(px):
                errors.append(f"{name}: layer '{layer}' is empty in frame {i}")
    return errors


def layer_images(data: dict) -> dict[str, list[Image.Image]]:
    """{layer: [frame images]} for the part's real layers."""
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
            img.putdata([pal[i] for i in px] if px else [(0, 0, 0, 0)] * (w * h))
            imgs.append(img)
        out[layer] = imgs
    return out


def compose(parts: dict[str, dict], names: list[str], sk: dict) -> list[Image.Image]:
    layers = {}
    for n in names:
        layers.update(parts[n])
    frames = []
    for i in range(len(sk["frames"])):
        img = Image.new("RGBA", (sk["w"], sk["h"]))
        for layer in sk["order"]:
            if layer in layers:
                img.alpha_composite(layers[layer][i])
        frames.append(img)
    return frames


def preview(title: str, frames: list[Image.Image], sk: dict) -> Image.Image:
    """All frames at 4x on a light background, then 1x, 2x and 3x on a game-like background."""
    w, h, s, pad = sk["w"], sk["h"], 4, 12
    tags = {f - 1: name for name, f, _ in sk["tags"]}
    big_w = len(frames) * (w * s + pad) + pad
    sheet = Image.new("RGBA", (max(big_w, 640), 30 + h * s + 2 * pad + h * 3 + pad + 20), (48, 48, 56, 255))
    d = ImageDraw.Draw(sheet)
    d.text((pad, 8), title, fill=(230, 230, 230, 255))
    for i, fr in enumerate(frames):
        x, y = pad + i * (w * s + pad), 30
        bg = Image.new("RGBA", (w * s, h * s), (214, 208, 196, 255))
        bg.alpha_composite(fr.resize((w * s, h * s), Image.NEAREST))
        sheet.alpha_composite(bg, (x, y))
        d.line([(x, y + 61 * s), (x + w * s - 1, y + 61 * s)], fill=(140, 120, 100, 255))
        d.text((x + 2, y + 2), f"f{i + 1} {tags.get(i, '')}", fill=(60, 60, 60, 255))
    y = 30 + h * s + pad
    x = pad
    for scale in (1, 2, 3):
        bg = Image.new("RGBA", (w * scale, h * scale), (70, 92, 84, 255))
        bg.alpha_composite(frames[0].resize((w * scale, h * scale), Image.NEAREST))
        sheet.alpha_composite(bg, (x, y))
        x += w * scale + pad
    return sheet


def main():
    sk = load_skeleton()
    scripts = sorted(ART.glob("*.lua"))
    scripts = [p for p in scripts if p.stem != "skeleton"]
    if not any(p.stem == "body" for p in scripts):
        raise SystemExit("art/body.lua is missing")

    datas, errors = {}, []
    for p in scripts:
        datas[p.stem] = run_part(p)
        errors += check(p.stem, datas[p.stem], sk)
    if errors:
        print("FAIL")
        for e in errors:
            print("  " + e)
        sys.exit(1)

    parts = {name: layer_images(d) for name, d in datas.items()}

    OUT.mkdir(parents=True, exist_ok=True)
    PREVIEWS.mkdir(exist_ok=True)
    digest = hashlib.sha256()
    for name, layers in parts.items():
        (OUT / name).mkdir(exist_ok=True)
        for layer, imgs in layers.items():
            sheet = Image.new("RGBA", (sk["w"] * len(imgs), sk["h"]))
            for i, img in enumerate(imgs):
                sheet.paste(img, (i * sk["w"], 0))
            path = OUT / name / f"{layer}.png"
            sheet.save(path)
            digest.update(sheet.tobytes())

    manifest = {
        "w": sk["w"], "h": sk["h"],
        "frames": [{"ms": f["ms"]} for f in sk["frames"]],
        "tags": {name: [a - 1, b - 1] for name, a, b in sk["tags"]},
        "order": sk["order"],
        "parts": {name: list(layers) for name, layers in parts.items()},
        "anchors": sk["anchors"],
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")

    gear = [n for n in parts if n != "body"]
    preview("body", compose(parts, ["body"], sk), sk).save(PREVIEWS / "body.png")
    for n in gear:
        preview(f"body + {n}", compose(parts, ["body", n], sk), sk).save(PREVIEWS / f"{n}.png")
    preview("all", compose(parts, list(parts), sk), sk).save(PREVIEWS / "all.png")

    print(f"OK  parts: {', '.join(parts)}")
    print(f"    sheets: {OUT}")
    print(f"    previews: {PREVIEWS}")
    print(f"    hash: {digest.hexdigest()[:16]}")


if __name__ == "__main__":
    main()
