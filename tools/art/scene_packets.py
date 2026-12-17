"""Build ordered native contact sheets inside the offline gallery sandbox."""
import hashlib
import json
from itertools import groupby

from PIL import Image

from inspect_scene import hud
from scene_motion import PROFILES, schedule, validate_profile


def digest(blob):
    return hashlib.sha256(blob).hexdigest()


def build(out, slug, bundle, index):
    """The index and captures must agree with the renderer schedule, including interior frames."""
    scene = bundle["scene"]
    profile = PROFILES.get(slug, {"hud": "unregistered"})
    if slug in PROFILES:
        validate_profile(profile, bundle)
    width, height = scene["width"], scene["height"]
    cols, rows = (2 if width <= 640 else 1), (2 if height <= 360 else 1)
    capacity = cols*rows
    frames = list(schedule(bundle))
    entries = index.read_text().splitlines()[1:]
    if len(entries) != len(frames):
        raise ValueError("incomplete motion index")
    sheets = []
    total = 0

    def group(frame):
        phase, x, _ = frame
        return f"x{x}" if phase == "stop" else phase

    for key, run in groupby(enumerate(frames), lambda item: group(item[1])):
        sequence = list(run)
        for start in range(0, len(sequence), capacity):
            cells = sequence[start:start+capacity]
            images = {"raw": Image.new("RGBA", (cols*width, rows*height))}
            if profile["hud"] == "expedition":
                images["hud"] = Image.new("RGBA", images["raw"].size)
            details = profile.get("details", [])
            if details:
                images["detail"] = Image.new("RGBA", (sum(d[2] for d in details),
                                                        len(cells)*max(d[3] for d in details)))
            for cell, (i, (phase, x, ms)) in enumerate(cells):
                prefix = "" if phase == "stop" else phase + "-"
                name = f"scene-{slug}-{prefix}x{x}-t{ms}.png"
                path = out / name
                if entries[i] != f"{digest(path.read_bytes())} {name}":
                    raise ValueError(f"missing, changed or reordered capture {name}")
                with Image.open(path, formats=["PNG"]) as source:
                    if source.size != (width, height):
                        raise ValueError(f"wrong dimensions for {name}")
                    image = source.convert("RGBA")
                at = (cell % cols*width, cell // cols*height)
                images["raw"].paste(image, at)
                if "hud" in images:
                    hud(image, x, profile["camera_y"])
                    images["hud"].paste(image, at)
                offset = 0
                for left, top, w, h, follow in details:
                    left -= (x*follow+50)//100
                    images["detail"].paste(image.crop((left, top, left+w, top+h)),
                                           (offset, cell*max(d[3] for d in details)))
                    offset += w
            sheet = dict(group=key, start=cells[0][0], count=len(cells), images={})
            for mode, image in images.items():
                path = out / f"sheet-{slug}-{key}-{sheet['start']:04}-{mode}.png"
                image.save(path, compress_level=1)
                total += path.stat().st_size
                if total > 768*1024**2 or path.stat().st_size > 16*1024**2:
                    raise ValueError("inspection sheets exceed gallery storage budget")
                sheet["images"][mode] = digest(path.read_bytes())
            sheets.append(sheet)
    manifest = out / f"scene-{slug}-sheets.md"
    manifest.write_text(json.dumps(dict(index=digest(index.read_bytes()), profile=profile,
                                       grid=[cols, rows], clips=bundle["clips"], sheets=sheets),
                                   sort_keys=True))
    return digest(manifest.read_bytes())
