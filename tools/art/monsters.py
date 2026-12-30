"""Generate the private Monster Library from a trusted checkout."""
import base64
import hashlib
import json
import re
import wave
from io import BytesIO
from pathlib import Path

from PIL import Image

import gallery
import monster_records

HERE = Path(__file__).parent
ART = "docs/art/studies/"


def encoded(data):
    return base64.b64encode(data).decode("ascii")


def png(path, files=None):
    """Embed a verified PNG or collect its original bytes beside the desk page."""
    data = path.read_bytes()
    try:
        with Image.open(BytesIO(data), formats=["PNG"]) as image:
            image.verify()
    except (OSError, SyntaxError) as error:
        raise ValueError(f"{path}: invalid PNG") from error
    if files is None:
        return encoded(data)
    name = hashlib.sha256(data).hexdigest() + ".png"
    files[name] = data
    return name


def clips_for(sheet):
    """Keep authored facing, frame order and duration, including single-facing studies."""
    clips = {}
    for tag in sheet["tags"]:
        name = tag["name"].lower()
        match = re.fullmatch(r"(.+)_(left|right)", name)
        label, facing = match.groups() if match else (name, "original")
        faces = clips.setdefault(label, {})
        if facing in faces:
            raise ValueError(f"{sheet['path']}: duplicate clip {name}")
        frames = list(range(tag["from"] - 1, tag["to"]))
        faces[facing] = dict(sheet=0, frames=frames, ms=[sheet["ms"][i] for i in frames])
    if not clips:
        raise ValueError(f"{sheet['path']}: missing animation tags")
    return clips


def revisions(ctx, sheets, clips, motion):
    """Approved game strips use the host clock in internal/creatureview/drawing.go."""
    sheet = gallery.entry(ctx, "Studies", ctx.root / motion["sheet"])
    if (sheet["w"], sheet["h"]) != (sheets[0]["w"], sheets[0]["h"]):
        raise ValueError(f"{sheet['path']}: incompatible cell dimensions")
    sheets.append(sheet)
    offset = 0
    for facing in ("left", "right"):
        for name, ticks in motion["clips"].items():
            frames = list(range(offset, offset + len(ticks)))
            offset += len(ticks)
            if name == "idle":
                frames.append(frames[0])
                ticks = [*ticks, motion["idleReturn"]]
            clips.setdefault(name, {})[facing] = dict(
                sheet=1, frames=frames, ms=[n * 1000 / 60 for n in ticks])
    if offset != len(sheet["ms"]):
        raise ValueError(f"{sheet['path']}: check approved frame count")


def package(ctx, *, portraits=None, only=None):
    """Package one field guide independently or validate and pack the whole library."""
    forms = monster_records.load(ctx.root, only=only)
    overrides = json.loads((HERE / "monster_motion.json").read_text())
    for form in forms:
        pack_media(ctx, form, portraits, overrides)
        if "study" in form:
            pack_media(ctx, form["study"], portraits, {})
    if only is None and overrides:
        raise ValueError(f"Unknown form in monster_motion.json: {sorted(overrides)}")
    return dict(forms=forms, traveller=png(ctx.root / ART / "traveller-refinish/traveller.png"),
                sky=png(ctx.root / ART / "glasswater-morning-sky/morning-sky.png"),
                banks=png(ctx.root / ART / "glasswater-distant-wetland/distant-wetland.png"))


def pack_media(ctx, form, portraits, overrides):
    sheets, clips = [], {}
    if form["source"]:
        source = ctx.root / form["source"]
        strip = monster_records.strip_path(source)
        sheet = gallery.entry(ctx, "Sprites" if source.name == "sprite.lua" else "Studies", strip)
        x, y = form["anchor"]
        if not (0 <= x <= sheet["w"] and 0 <= y <= sheet["h"]):
            raise ValueError(f"{source}: anchor outside cell")
        sheets.append(sheet)
        clips = clips_for(sheet)
        if form["id"] in overrides:
            revisions(ctx, sheets, clips, overrides.pop(form["id"]))
    if form["status"] in ("Ready for integration", "Game-ready"):
        missing = {"idle", "hurt", "defeat"} - clips.keys()
        if missing:
            raise ValueError(f"{form['id']}: missing {sorted(missing)}")
    effects = {}
    for cue, path in form["sounds"].items():
        if cue not in clips:
            raise ValueError(f"{form['id']}: sound refers to unknown clip {cue}")
        raw = (ctx.root / path).read_bytes()
        with wave.open(BytesIO(raw)) as audio:
            if not audio.getnframes():
                raise ValueError(f"{path}: empty effect")
        effects[cue] = encoded(raw)
    # Discard unordered Lua tag dictionaries once converted to ordered poses.
    images = [{key: sheet[key] for key in ("w", "h", "path", "image")} for sheet in sheets]
    form.update(sheets=images, clips=clips, effects=effects,
                portrait=png(ctx.root / form["concept"], portraits) if form["concept"] else None)


def page(ctx, *, portraits=None):
    # A single script containing the full-size paintings can stall Chromium.
    # Reuse the desk's content hashes, embedding one data block per original
    # in the standalone file so the viewer only reads the selected portrait.
    images = {} if portraits is None else portraits
    data = package(ctx, portraits=images)
    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    html = (HERE / "monsters.html").read_text().replace("/*DATA*/", payload)
    blocks = ""
    if portraits is None:
        blocks = "\n".join(f'<script type="image/png" id="{name}">{encoded(raw)}</script>'
                           for name, raw in images.items())
    return html.replace("<!--PORTRAITS-->", blocks)
